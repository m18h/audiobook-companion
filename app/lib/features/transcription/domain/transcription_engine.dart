import '../../settings/domain/app_settings.dart';

class EngineSegment {
  const EngineSegment({
    required this.startMs,
    required this.endMs,
    required this.text,
  });

  /// Relative to the start of the transcribed clip.
  final int startMs;
  final int endMs;
  final String text;
}

/// A stretch of an audio file; [endMs] 0 means up to its end.
class AudioClip {
  const AudioClip(this.path, {this.startMs = 0, this.endMs = 0});

  final String path;
  final int startMs;
  final int endMs;

  /// ffmpeg input options. Seeks on the input side: fast on long files, and
  /// accurate because the audio is always re-encoded.
  String get ffmpegInput => [
        if (startMs > 0) '-ss ${_seconds(startMs)}',
        if (endMs > 0) '-t ${_seconds(endMs - startMs)}',
        '-i "$path"',
      ].join(' ');

  static String _seconds(int ms) => (ms / 1000).toStringAsFixed(3);
}

/// Helps an engine spell names; never adds content. On-device whisper has no
/// way to take it.
class TranscriptionHints {
  const TranscriptionHints({this.title, this.author, this.names = const []});

  final String? title;
  final String? author;

  /// Characters and places found so far.
  final List<String> names;
}

/// Escape hatch: whisper_ggml hides behind this so the binding can be
/// swapped (own FFI, cloud) without touching the pipeline.
abstract class TranscriptionEngine {
  Future<bool> isModelInstalled(SpeechModelTier tier);

  Future<void> downloadModel(SpeechModelTier tier);

  /// Transcribe a clip (mp3/m4a/wav — conversion handled internally).
  Future<List<EngineSegment>> transcribeFile(
    AudioClip audio, {
    required SpeechModelTier tier,
    TranscriptionHints hints = const TranscriptionHints(),
    void Function(int percent)? onProgress,
  });
}
