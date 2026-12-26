import 'dart:convert';
import 'dart:ffi' as ffi;
import 'dart:io';
import 'dart:isolate';

import 'package:ffi/ffi.dart';
import 'package:ffmpeg_kit_flutter_new_min/ffmpeg_kit.dart';
import 'package:ffmpeg_kit_flutter_new_min/return_code.dart';
import 'package:flutter/foundation.dart' show debugPrint;
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:whisper_ggml/whisper_ggml.dart';

import '../../settings/domain/app_settings.dart';
import '../domain/transcription_engine.dart';
import 'chunked_transcriber.dart';
import 'whisper_ggml_engine.dart';

typedef _TranscribeC = ffi.Pointer<Utf8> Function(
    ffi.Pointer<Utf8> modelPath,
    ffi.Pointer<Utf8> wavPath,
    ffi.Pointer<Utf8> lang,
    ffi.Int32 nThreads,
    ffi.Int32 useGpu,
    ffi.Pointer<ffi.NativeFunction<ffi.Void Function(ffi.Int32)>> progress);
typedef _TranscribeDart = ffi.Pointer<Utf8> Function(
    ffi.Pointer<Utf8>,
    ffi.Pointer<Utf8>,
    ffi.Pointer<Utf8>,
    int,
    int,
    ffi.Pointer<ffi.NativeFunction<ffi.Void Function(ffi.Int32)>>);
typedef _FreeC = ffi.Void Function(ffi.Pointer<Utf8>);
typedef _FreeDart = void Function(ffi.Pointer<Utf8>);
typedef _GpuCountC = ffi.Int32 Function();
typedef _GpuCountDart = int Function();

ffi.DynamicLibrary _openLib() =>
    ffi.DynamicLibrary.open('libcompanion_whisper.so');

/// Top-level isolate body: must only close over its sendable parameters.
/// (Same unsendable-closure-context trap as the iOS engine.)
(String?, int) _isolateTranscribe(
    String modelPath, String wavPath, int progressAddr) {
  final lib = _openLib();
  final gpuCount = lib.lookupFunction<_GpuCountC, _GpuCountDart>(
      'wm_gpu_device_count')();
  final transcribe =
      lib.lookupFunction<_TranscribeC, _TranscribeDart>('wm_transcribe');
  final free = lib.lookupFunction<_FreeC, _FreeDart>('wm_free');
  final modelC = modelPath.toNativeUtf8();
  final wavC = wavPath.toNativeUtf8();
  final langC = 'en'.toNativeUtf8();
  try {
    final out = transcribe(
      modelC,
      wavC,
      langC,
      4,
      1,
      ffi.Pointer.fromAddress(progressAddr),
    );
    if (out == ffi.nullptr) return (null, gpuCount);
    final result = out.toDartString();
    free(out);
    return (result, gpuCount);
  } finally {
    malloc.free(modelC);
    malloc.free(wavC);
    malloc.free(langC);
  }
}

/// Narrow scope on purpose — only sendable locals exist here.
Future<(String?, int)> _runNativeTranscribe(
        String modelPath, String wavPath, int progressAddr) =>
    Isolate.run(() => _isolateTranscribe(modelPath, wavPath, progressAddr));

/// Android engine: whisper.cpp with the Vulkan backend, statically linked
/// into the vendored libcompanion_whisper.so.
///
/// Adreno drivers can abort the whole process on a bad shader/pipeline
/// (uncatchable from Dart), so GPU is probe-gated: a "probing" flag is
/// persisted, a ~12s clip is transcribed on the GPU, and the flag is
/// cleared — if the app dies inside that short window, the next launch
/// finds the flag still set and permanently routes this device to the CPU
/// engine (whisper_ggml's own lib, which never touches Vulkan). A clean
/// probe that actually finds a GPU device marks the device good.
class WhisperVulkanEngine implements TranscriptionEngine {
  WhisperVulkanEngine() {
    // Fail fast if the vendored lib isn't present (tests, other ABIs).
    _openLib().lookup<ffi.NativeFunction<_TranscribeC>>('wm_transcribe');
  }

  // v2: the probe became a short clip instead of a whole chapter, and v1
  // verdicts could be falsely 'cpu' (any force-kill during a long first
  // transcription looked like a driver crash) — so the key was bumped to
  // discard them. Public so the queue screen can surface the verdict.
  static const kVerdictPref = 'whisperGpu.verdict2'; // 'gpu' | 'cpu'
  static const _kVerdict = kVerdictPref;
  static const _kProbing = 'whisperGpu.probing2';

  final WhisperGgmlEngine _cpuFallback = WhisperGgmlEngine();
  final WhisperController _controller = WhisperController();

  @override
  Future<bool> isModelInstalled(SpeechModelTier tier) =>
      _cpuFallback.isModelInstalled(tier);

  @override
  Future<void> downloadModel(SpeechModelTier tier) =>
      _cpuFallback.downloadModel(tier);

  WhisperModel _modelFor(SpeechModelTier tier) => switch (tier) {
        SpeechModelTier.tiny => WhisperModel.tiny,
        SpeechModelTier.small => WhisperModel.small,
        SpeechModelTier.medium => WhisperModel.medium,
        SpeechModelTier.large => WhisperModel.large,
      };

  @override
  Future<List<EngineSegment>> transcribeFile(
    AudioClip audio, {
    required SpeechModelTier tier,
    TranscriptionHints hints = const TranscriptionHints(),
    void Function(int percent)? onProgress,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    var verdict = prefs.getString(_kVerdict);
    if (verdict == null && (prefs.getBool(_kProbing) ?? false)) {
      // A previous probe never finished — the driver likely killed the app.
      // The probe is only a ~12s clip, so an unlucky force-kill collision
      // is far less likely than a real driver abort.
      debugPrint('[whisper-vk] unfinished GPU probe found; '
          'blacklisting GPU on this device');
      verdict = 'cpu';
      await prefs.setString(_kVerdict, verdict);
      await prefs.remove(_kProbing);
    }
    if (verdict == 'cpu') {
      return _cpuFallback.transcribeFile(audio,
          tier: tier, onProgress: onProgress);
    }

    final modelPath = await _controller.getPath(_modelFor(tier));

    if (verdict == null) {
      // Probe with a short clip cut straight from the source — never
      // convert the whole chapter up front (a 16h single-chapter book is
      // multi-GB as PCM).
      final tmp = await getTemporaryDirectory();
      final probePath = '${tmp.path}/wv_probe.wav';
      final clip = await FFmpegKit.execute(
          '-y ${audio.ffmpegInput} -t 12 -ar 16000 -ac 1 -c:a pcm_s16le '
          '"$probePath"');
      if (ReturnCode.isSuccess(await clip.getReturnCode())) {
        debugPrint('[whisper-vk] probing Vulkan with a 12s clip…');
        await prefs.setBool(_kProbing, true);
        final sw = Stopwatch()..start();
        final (probeJson, probeGpus) =
            await _runNativeTranscribe(modelPath, probePath, 0);
        await prefs.remove(_kProbing);
        // No GPU device (missing driver, emulator) means our generic CPU
        // build would be used; whisper_ggml's tuned CPU lib is the better
        // home for that case.
        verdict = (probeJson != null && probeGpus > 0) ? 'gpu' : 'cpu';
        await prefs.setString(_kVerdict, verdict);
        debugPrint('[whisper-vk] probe verdict: $verdict '
            '(gpus=$probeGpus ok=${probeJson != null} '
            'elapsed=${sw.elapsed.inMilliseconds}ms)');
        try {
          await File(probePath).delete();
        } catch (_) {
          // Temp cleanup is best-effort.
        }
      } else {
        // Couldn't cut a probe clip — don't risk a long unguarded GPU run.
        verdict = 'cpu';
        await prefs.setString(_kVerdict, verdict);
        debugPrint('[whisper-vk] probe clip failed; settling cpu');
      }
      if (verdict == 'cpu') {
        return _cpuFallback.transcribeFile(audio,
            tier: tier, onProgress: onProgress);
      }
    }

    // Verdict 'gpu' — chunked so huge chapters never become one buffer.
    final sw = Stopwatch()..start();
    final segments = await transcribeChunked(
      audio: audio,
      onProgress: onProgress,
      transcribeChunk: (wavPath, onChunkPercent) async {
        // Progress arrives from whisper's worker threads; a
        // listener-callable delivers it safely onto this isolate.
        final callable =
            ffi.NativeCallable<ffi.Void Function(ffi.Int32)>.listener(
                (int p) => onChunkPercent(p));
        try {
          final (json, _) = await _runNativeTranscribe(
              modelPath, wavPath, callable.nativeFunction.address);
          if (json == null) {
            throw Exception('Vulkan transcription failed');
          }
          return engineSegmentsFromShimJson(
              jsonDecode(json) as Map<String, dynamic>);
        } finally {
          callable.close();
        }
      },
    );
    debugPrint(
        '[whisper-vk] gpu run done in ${sw.elapsed.inSeconds}s '
        '(${segments.length} segments)');
    return segments;
  }
}
