import '../../settings/domain/app_settings.dart';

class EngineSegment {
  const EngineSegment({
    required this.startMs,
    required this.endMs,
    required this.text,
  });

  /// Relative to the start of the transcribed file.
  final int startMs;
  final int endMs;
  final String text;
}

/// Escape hatch: whisper_ggml hides behind this so the binding can be
/// swapped (own FFI, cloud) without touching the pipeline.
abstract class TranscriptionEngine {
  Future<bool> isModelInstalled(SpeechModelTier tier);

  Future<void> downloadModel(SpeechModelTier tier);

  /// Transcribe an audio file (mp3/m4a/wav — conversion handled internally).
  Future<List<EngineSegment>> transcribeFile(
    String audioPath, {
    required SpeechModelTier tier,
    void Function(int percent)? onProgress,
  });
}
