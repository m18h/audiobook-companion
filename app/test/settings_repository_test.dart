import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:audiobook_companion/features/settings/data/settings_repository.dart';
import 'package:audiobook_companion/features/settings/domain/app_settings.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('settings round-trip through shared_preferences', () async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final repo = SettingsRepository(prefs);

    const settings = AppSettings(
      serverUrl: 'http://companion.home.lan:8484',
      viaCompanion: true,
      username: 'michael',
      userId: 'usr_123',
      libraryId: 'lib_abc',
      lastBookId: 'li_xyz',
      allowInsecureHttp: true,
      connected: true,
      onboarded: true,
      spoilerProtection: false,
      artStyle: ArtStyle.ink,
      speechModel: SpeechModelTier.medium,
      geminiKeySet: true,
      skipSeconds: 15,
      themePref: ThemePref.dark,
      accentName: 'Jade',
    );
    await repo.save(settings);

    final loaded = SettingsRepository(prefs).load();
    expect(loaded, settings);
  });

  test('missing or corrupt payload falls back to defaults', () async {
    SharedPreferences.setMockInitialValues({'settings.v1': '{not json'});
    final prefs = await SharedPreferences.getInstance();
    expect(SettingsRepository(prefs).load(), const AppSettings());
  });
}
