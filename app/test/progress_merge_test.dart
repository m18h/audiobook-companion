import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:audiobook_companion/features/player/application/progress_controller.dart';
import 'package:audiobook_companion/features/settings/application/settings_controller.dart';
import 'package:audiobook_companion/features/settings/domain/app_settings.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  Future<ProviderContainer> makeContainer(
      [Map<String, Object> initial = const {},
      AppSettings settings = const AppSettings()]) async {
    SharedPreferences.setMockInitialValues(initial);
    final prefs = await SharedPreferences.getInstance();
    final container = ProviderContainer(overrides: [
      sharedPreferencesProvider.overrideWithValue(prefs),
      initialSettingsProvider.overrideWithValue(settings),
    ]);
    addTearDown(container.dispose);
    return container;
  }

  test('furthest is monotonic: scrubbing back never regresses it', () async {
    final container = await makeContainer();
    final c = container.read(progressControllerProvider.notifier);
    c.update('b1', 5000);
    c.update('b1', 2000);
    expect(c.of('b1').currentMs, 2000);
    expect(c.of('b1').furthestMs, 5000);
  });

  test('server merge: the later listening sets current, furthest advances',
      () async {
    final container = await makeContainer();
    final c = container.read(progressControllerProvider.notifier);
    c.update('b1', 9000);
    c.mergeServer({
      'b1': (currentMs: 4000, lastUpdateMs: 100),
      'b2': (currentMs: 7000, lastUpdateMs: 200),
    });
    // Local furthest ahead of server: untouched; current kept.
    expect(c.of('b1').furthestMs, 9000);
    expect(c.of('b1').currentMs, 9000);
    // Local update() stamped now — a stale server lastUpdate can't rewind it.
    expect(c.of('b1').updatedAtMs, greaterThan(100));
    // New book from server: both seeded, recency adopted.
    expect(c.of('b2').furthestMs, 7000);
    expect(c.of('b2').currentMs, 7000);
    expect(c.of('b2').updatedAtMs, 200);

    c.mergeServer({'b1': (currentMs: 12000, lastUpdateMs: 300)});
    expect(c.of('b1').furthestMs, 12000);
  });

  test('each account keeps its own places; the old list goes to the first',
      () async {
    final container = await makeContainer(
      {'progress.v1': '{"b1":{"c":7000,"f":9000,"u":5}}'},
      const AppSettings(connected: true, userId: 'u1'),
    );
    int current() =>
        container.read(progressControllerProvider)['b1']?.currentMs ?? 0;
    expect(current(), 7000);
    void signIn(String user) =>
        container.read(settingsControllerProvider.notifier).connect(
            serverUrl: 'http://x', viaCompanion: false, username: user,
            userId: user);
    container.read(progressControllerProvider.notifier).update('b1', 8000);
    signIn('u2');
    expect(current(), 0);
    signIn('u1');
    expect(current(), 8000);
  });

  test('progress persists while it keeps changing', () async {
    final container = await makeContainer();
    final c = container.read(progressControllerProvider.notifier);
    // Playback: an update every second, never a quiet moment.
    for (var i = 0; i < 5; i++) {
      c.update('b1', 5000 + i);
      await Future<void>.delayed(const Duration(milliseconds: 500));
    }

    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString('progress.v1');
    expect(raw, isNotNull);
    expect(raw, contains('"b1"'));
  });
}
