import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app/app.dart';
import 'core/abs/token_controller.dart';
import 'core/platform/pipeline_notifications.dart';
import 'core/storage/secure_store.dart';
import 'core/utils/mock_flags.dart';
import 'features/player/application/playback_providers.dart';
import 'features/player/data/just_audio_engine.dart';
import 'features/settings/application/settings_controller.dart';
import 'features/settings/data/settings_repository.dart';
import 'features/settings/domain/app_settings.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await PipelineNotifications.init();

  final prefs = await SharedPreferences.getInstance();
  var initial = const AppSettings();
  AuthTokens? tokens;

  if (!mockSignedIn) {
    initial = SettingsRepository(prefs).load();
    final secure = SecureStore();
    final access = await secure.readAccessToken();
    if (access != null) {
      tokens =
          AuthTokens(access: access, refresh: await secure.readRefreshToken());
    }
    // `connected` is only trusted alongside a stored token; same for the
    // Gemini key flag.
    if (initial.connected && tokens == null) {
      initial = initial.copyWith(connected: false);
    }
    if (initial.geminiKeySet && (await secure.readGeminiKey()) == null) {
      initial = initial.copyWith(geminiKeySet: false);
    }
  }

  final engine = mockSignedIn
      ? null
      : await JustAudioEngine.create(skipSeconds: initial.skipSeconds);

  runApp(ProviderScope(
    overrides: [
      if (engine != null) playbackEngineProvider.overrideWithValue(engine),
      sharedPreferencesProvider.overrideWithValue(prefs),
      initialSettingsProvider.overrideWithValue(initial),
      initialTokensProvider.overrideWithValue(tokens),
    ],
    child: const AudiobookCompanionApp(),
  ));
}
