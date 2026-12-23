import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:diorama/features/player/application/progress_controller.dart';
import 'package:diorama/features/settings/application/settings_controller.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  Future<ProviderContainer> makeContainer(
      [Map<String, Object> initial = const {}]) async {
    SharedPreferences.setMockInitialValues(initial);
    final prefs = await SharedPreferences.getInstance();
    final container = ProviderContainer(overrides: [
      sharedPreferencesProvider.overrideWithValue(prefs),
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

  test('server merge only advances furthest and fills empty current',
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

  test('progress persists to prefs and reloads', () async {
    final container = await makeContainer();
    final c = container.read(progressControllerProvider.notifier);
    c.update('b1', 5000);
    // The persist is debounced ~2s.
    await Future<void>.delayed(const Duration(milliseconds: 2300));

    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString('progress.v1');
    expect(raw, isNotNull);
    expect(raw, contains('"b1"'));
  });
}
