import '../../settings/domain/app_settings.dart';
import '../domain/transcription_engine.dart';

/// Picks cloud vs local per call, so flipping the setting (or the GPU
/// verdict settling) takes effect on the very next chapter without
/// rebuilding providers.
class RoutedTranscriptionEngine implements TranscriptionEngine {
  RoutedTranscriptionEngine({
    required this.local,
    required this.cloud,
    required this.cloudWanted,
  });

  final TranscriptionEngine local;
  final TranscriptionEngine cloud;

  /// True when the device should transcribe in the cloud right now
  /// (opt-in on + key present + GPU verdict settled on CPU).
  final Future<bool> Function() cloudWanted;

  @override
  Future<bool> isModelInstalled(SpeechModelTier tier) async =>
      await cloudWanted() || await local.isModelInstalled(tier);

  @override
  Future<void> downloadModel(SpeechModelTier tier) async {
    if (await cloudWanted()) return;
    await local.downloadModel(tier);
  }

  @override
  Future<List<EngineSegment>> transcribeFile(
    AudioClip audio, {
    required SpeechModelTier tier,
    TranscriptionHints hints = const TranscriptionHints(),
    void Function(int percent)? onProgress,
  }) async =>
      (await cloudWanted() ? cloud : local).transcribeFile(audio,
          tier: tier, hints: hints, onProgress: onProgress);
}
