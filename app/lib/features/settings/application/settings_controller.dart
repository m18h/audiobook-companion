import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/utils/mock_flags.dart';
import '../data/settings_repository.dart';
import '../domain/app_settings.dart';

part 'settings_controller.g.dart';

/// Overridden in main.dart with the real instance loaded before runApp.
@Riverpod(keepAlive: true)
SharedPreferences sharedPreferences(Ref ref) =>
    throw UnimplementedError('override in main()');

@Riverpod(keepAlive: true)
SettingsRepository settingsRepository(Ref ref) =>
    SettingsRepository(ref.watch(sharedPreferencesProvider));

/// Initial settings snapshot, loaded at bootstrap. Defaults to empty so
/// widget tests don't need overrides.
@Riverpod(keepAlive: true)
AppSettings initialSettings(Ref ref) => const AppSettings();

@Riverpod(keepAlive: true)
class SettingsController extends _$SettingsController {
  @override
  AppSettings build() => mockSignedIn
      ? const AppSettings(
          serverUrl: 'abs.home.lan:13378',
          username: 'michael',
          connected: true,
          onboarded: true,
          speechModel: SpeechModelTier.small,
          geminiKeySet: true,
        )
      : ref.read(initialSettingsProvider);

  void _set(AppSettings next) {
    state = next;
    if (!mockSignedIn) {
      // Fire-and-forget persistence; prefs writes are serialized internally.
      ref.read(settingsRepositoryProvider).save(next);
    }
  }

  void connect({
    required String serverUrl,
    required String username,
    String? userId,
    String? libraryId,
    bool allowInsecureHttp = false,
  }) {
    _set(state.copyWith(
      serverUrl: serverUrl,
      username: username,
      userId: userId,
      libraryId: libraryId,
      allowInsecureHttp: allowInsecureHttp || state.allowInsecureHttp,
      connected: true,
    ));
  }

  void signOut() => _set(state.copyWith(connected: false, lastBookId: null));

  void completeOnboarding() => _set(state.copyWith(onboarded: true));

  void setDioramaServerUrl(String? url) =>
      _set(state.copyWith(dioramaServerUrl: url));

  void setLastBookId(String? id) => _set(state.copyWith(lastBookId: id));

  void setSpoilerProtection(bool v) =>
      _set(state.copyWith(spoilerProtection: v));

  void setProcessOnlyWhileCharging(bool v) =>
      _set(state.copyWith(processOnlyWhileCharging: v));

  void setDownloadOnWifiOnly(bool v) =>
      _set(state.copyWith(downloadOnWifiOnly: v));

  void setArtStyle(ArtStyle v) => _set(state.copyWith(artStyle: v));

  void setSpeechModel(SpeechModelTier? v) =>
      _set(state.copyWith(speechModel: v));

  void setGeminiKeySet(bool v) => _set(state.copyWith(geminiKeySet: v));

  void setCloudTranscription(bool v) =>
      _set(state.copyWith(cloudTranscription: v));

  void setSkipSeconds(int v) => _set(state.copyWith(skipSeconds: v));

  void setThemePref(ThemePref v) => _set(state.copyWith(themePref: v));

  void setAccentName(String v) => _set(state.copyWith(accentName: v));
}
