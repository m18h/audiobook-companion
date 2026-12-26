import 'dart:io';

import 'package:whisper_ggml/whisper_ggml.dart';

import '../../settings/domain/app_settings.dart';
import '../domain/transcription_engine.dart';
import 'chunked_transcriber.dart';

WhisperModel _modelFor(SpeechModelTier tier) => switch (tier) {
      SpeechModelTier.tiny => WhisperModel.tiny,
      SpeechModelTier.small => WhisperModel.small,
      SpeechModelTier.medium => WhisperModel.medium,
      SpeechModelTier.large => WhisperModel.large,
    };

class WhisperGgmlEngine implements TranscriptionEngine {
  final WhisperController _controller = WhisperController();

  @override
  Future<bool> isModelInstalled(SpeechModelTier tier) async {
    final path = await _controller.getPath(_modelFor(tier));
    final f = File(path);
    return await f.exists() && (await f.length()) > 1024 * 1024;
  }

  @override
  Future<void> downloadModel(SpeechModelTier tier) async {
    await _controller.downloadModel(_modelFor(tier));
    if (!await isModelInstalled(tier)) {
      throw Exception('Model download failed (${tier.label})');
    }
  }

  @override
  Future<List<EngineSegment>> transcribeFile(
    AudioClip audio, {
    required SpeechModelTier tier,
    TranscriptionHints hints = const TranscriptionHints(),
    void Function(int percent)? onProgress,
  }) {
    // Chunked: the plugin loads the whole file natively — a 16h
    // single-chapter book as one buffer is an OOM kill on any device.
    return transcribeChunked(
      audio: audio,
      onProgress: onProgress,
      transcribeChunk: (wavPath, onChunkPercent) async {
        final result = await _controller.transcribe(
          model: _modelFor(tier),
          audioPath: wavPath,
          lang: 'en',
          withSegments: true,
          keepModelLoaded: true,
          onProgress: onChunkPercent,
        );
        final segments = result?.transcription.segments ?? const [];
        return [
          for (final s in segments)
            if (s.text.trim().isNotEmpty)
              EngineSegment(
                startMs: s.fromTs.inMilliseconds,
                endMs: s.toTs.inMilliseconds,
                text: s.text.trim(),
              ),
        ];
      },
    );
  }
}
