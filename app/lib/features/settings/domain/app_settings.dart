import 'package:freezed_annotation/freezed_annotation.dart';

part 'app_settings.freezed.dart';
part 'app_settings.g.dart';

enum ThemePref { light, dark, system }

enum ArtStyle { storybook, painterly, ink }

extension ArtStyleLabel on ArtStyle {
  String get label => switch (this) {
        ArtStyle.storybook => 'Storybook',
        ArtStyle.painterly => 'Painterly',
        ArtStyle.ink => 'Ink',
      };
}

enum SpeechModelTier { tiny, small, medium, large }

extension SpeechModelInfo on SpeechModelTier {
  String get label => switch (this) {
        SpeechModelTier.tiny => 'Tiny',
        SpeechModelTier.small => 'Small',
        SpeechModelTier.medium => 'Medium',
        SpeechModelTier.large => 'Large',
      };

  String get size => switch (this) {
        SpeechModelTier.tiny => '75 MB',
        SpeechModelTier.small => '466 MB',
        SpeechModelTier.medium => '1.5 GB',
        SpeechModelTier.large => '3.1 GB',
      };

  int get speedPips => switch (this) {
        SpeechModelTier.tiny => 3,
        SpeechModelTier.small => 3,
        SpeechModelTier.medium => 2,
        SpeechModelTier.large => 1,
      };

  int get accuracyPips => switch (this) {
        SpeechModelTier.tiny => 1,
        SpeechModelTier.small => 1,
        SpeechModelTier.medium => 2,
        SpeechModelTier.large => 3,
      };

  String get note => switch (this) {
        SpeechModelTier.tiny =>
          'Smallest and fastest — rough accuracy. Good for testing.',
        SpeechModelTier.small => 'Fastest. Fine for clear, single-narrator books.',
        SpeechModelTier.medium => 'Best balance for most audiobooks.',
        SpeechModelTier.large =>
          'Most accurate with accents and full casts. Overnight, plugged in.',
      };
}

@freezed
abstract class AppSettings with _$AppSettings {
  const factory AppSettings({
    // Connection. The password is NEVER stored; tokens live in secure
    // storage only — `connected` is only trusted alongside a stored token.
    String? serverUrl,
    String? username,
    String? userId,
    String? libraryId,
    String? lastBookId,
    @Default(false) bool allowInsecureHttp,
    @Default(false) bool connected,
    @Default(false) bool onboarded,
    // Self-hosted Diorama server (normalized base URL). When set and
    // reachable, books process there; this device's pipeline is the
    // fallback. Auth reuses the ABS token — nothing extra stored.
    String? dioramaServerUrl,
    // Companion
    @Default(true) bool spoilerProtection,
    @Default(true) bool processOnlyWhileCharging,
    @Default(true) bool downloadOnWifiOnly,
    @Default(ArtStyle.storybook) ArtStyle artStyle,
    SpeechModelTier? speechModel,
    @Default(false) bool geminiKeySet,
    // Cloud transcription for devices whose GPU probe settled on CPU:
    // chapter audio is uploaded to the user's own Gemini key. Explicit
    // opt-in — audio leaving the device is a different privacy promise.
    @Default(false) bool cloudTranscription,
    // Playback
    @Default(30) int skipSeconds,
    // Appearance
    @Default(ThemePref.system) ThemePref themePref,
    @Default('Cobalt') String accentName,
  }) = _AppSettings;

  const AppSettings._();

  factory AppSettings.fromJson(Map<String, dynamic> json) =>
      _$AppSettingsFromJson(json);

  static const skipOptions = [5, 10, 15, 20, 30];
}
