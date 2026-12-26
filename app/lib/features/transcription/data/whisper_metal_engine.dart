import 'dart:convert';
import 'dart:ffi' as ffi;
import 'dart:isolate';

import 'package:ffi/ffi.dart';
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
    ffi.Pointer<ffi.NativeFunction<ffi.Void Function(ffi.Int32)>> progress);
typedef _TranscribeDart = ffi.Pointer<Utf8> Function(
    ffi.Pointer<Utf8>,
    ffi.Pointer<Utf8>,
    ffi.Pointer<Utf8>,
    int,
    ffi.Pointer<ffi.NativeFunction<ffi.Void Function(ffi.Int32)>>);
typedef _FreeC = ffi.Void Function(ffi.Pointer<Utf8>);
typedef _FreeDart = void Function(ffi.Pointer<Utf8>);

ffi.DynamicLibrary _openLib() =>
    ffi.DynamicLibrary.open('WhisperMetal.framework/WhisperMetal');

/// Top-level isolate body: must only close over its sendable parameters.
/// (A closure inside the engine method shares its context with the progress
/// listener's closure and drags unsendable objects across the isolate
/// boundary — "object is unsendable: _Future".)
String? _isolateTranscribe(String modelPath, String wavPath, int progressAddr) {
  final lib = _openLib();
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
      ffi.Pointer.fromAddress(progressAddr),
    );
    if (out == ffi.nullptr) return null;
    final result = out.toDartString();
    free(out);
    return result;
  } finally {
    malloc.free(modelC);
    malloc.free(wavC);
    malloc.free(langC);
  }
}

/// Narrow scope on purpose — only sendable locals exist here.
Future<String?> _runNativeTranscribe(
        String modelPath, String wavPath, int progressAddr) =>
    Isolate.run(() => _isolateTranscribe(modelPath, wavPath, progressAddr));

/// iOS engine: whisper.cpp with Metal via the vendored WhisperMetal pod.
/// Model download/storage still goes through whisper_ggml (same ggml-*.bin
/// files); only inference is replaced. Throws on construction when the
/// native library isn't present — callers fall back to the CPU engine.
class WhisperMetalEngine implements TranscriptionEngine {
  WhisperMetalEngine() {
    // Fail fast if the framework isn't linked (e.g. tests on macOS).
    _openLib().lookup<ffi.NativeFunction<_TranscribeC>>('wm_transcribe');
  }

  final WhisperGgmlEngine _models = WhisperGgmlEngine();
  final WhisperController _controller = WhisperController();

  @override
  Future<bool> isModelInstalled(SpeechModelTier tier) =>
      _models.isModelInstalled(tier);

  @override
  Future<void> downloadModel(SpeechModelTier tier) =>
      _models.downloadModel(tier);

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
    final modelPath = await _controller.getPath(_modelFor(tier));

    // Chunked: a single-chapter 16h book as one buffer is a jetsam kill.
    // The native context stays loaded across chunks (keepModelLoaded).
    return transcribeChunked(
      audio: audio,
      onProgress: onProgress,
      transcribeChunk: (wavPath, onChunkPercent) async {
        // Progress arrives from whisper's worker threads; a
        // listener-callable delivers it safely onto this isolate.
        final callable =
            ffi.NativeCallable<ffi.Void Function(ffi.Int32)>.listener(
                (int p) => onChunkPercent(p));
        try {
          // The native call blocks for minutes — run in a worker isolate.
          final json = await _runNativeTranscribe(
              modelPath, wavPath, callable.nativeFunction.address);
          if (json == null) {
            throw Exception('Metal transcription failed');
          }
          return engineSegmentsFromShimJson(
              jsonDecode(json) as Map<String, dynamic>);
        } finally {
          callable.close();
        }
      },
    );
  }
}
