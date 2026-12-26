import 'package:diorama/core/abs/token_controller.dart';
import 'package:diorama/core/db/app_database.dart';
import 'package:diorama/core/db/db_provider.dart';
import 'package:diorama/core/diorama/diorama_api.dart';
import 'package:diorama/features/ai/presentation/companion_art.dart';
import 'package:diorama/features/player/application/progress_controller.dart';
import 'package:diorama/features/player/domain/book_progress.dart';
import 'package:diorama/features/settings/application/settings_controller.dart';
import 'package:diorama/features/settings/domain/app_settings.dart';
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  Future<Set<String>> artAt(int furthestMs, {bool protect = true}) async {
    SharedPreferences.setMockInitialValues({});
    final db = AppDatabase(NativeDatabase.memory());
    await db.insertChapters([
      for (final i in [0, 1])
        BookChaptersCompanion.insert(
          bookId: 'b',
          idx: i,
          title: 'Ch $i',
          startMs: i * 600000,
          endMs: (i + 1) * 600000,
        ),
    ]);
    for (final (kind, target, ch) in [
      ('chapterArt', 'ch0', 0),
      ('chapterArt', 'ch1', 1),
      ('portrait', 'wren', 1),
    ]) {
      await db.upsertImageAsset(ImageAssetsCompanion.insert(
        id: target,
        bookId: 'b',
        kind: kind,
        targetId: target,
        chapterIdx: ch,
        filePath: '/$target.png',
        cacheKey: target,
        createdAt: 1,
      ));
    }
    final c = ProviderContainer(overrides: [
      sharedPreferencesProvider
          .overrideWithValue(await SharedPreferences.getInstance()),
      initialSettingsProvider
          .overrideWithValue(AppSettings(spoilerProtection: protect)),
      initialTokensProvider.overrideWithValue(null),
      appDatabaseProvider.overrideWithValue(db),
      dioramaApiProvider.overrideWithValue(null),
      bookProgressProvider('b').overrideWithValue(
          BookProgress(currentMs: furthestMs, furthestMs: furthestMs)),
    ]);
    addTearDown(() async {
      c.dispose();
      await db.close();
    });
    final seen = <Set<String>>[];
    c.listen(bookArtPathsProvider('b'), (_, next) {
      if (next.value case final v?) seen.add(v.keys.toSet());
    });
    // Chapters and images both arrive through streams.
    await pumpEventQueue(times: 200);
    return seen.last;
  }

  test('chapter art waits for the end of its chapter, portraits do not',
      () async {
    expect(await artAt(300000), {'portrait/wren/0'});
    expect(await artAt(900000), {'chapterArt/ch0/0', 'portrait/wren/0'});
    expect(await artAt(1200000),
        {'chapterArt/ch0/0', 'chapterArt/ch1/0', 'portrait/wren/0'});
  });

  test('without spoiler protection all art shows', () async {
    expect(await artAt(0, protect: false),
        {'chapterArt/ch0/0', 'chapterArt/ch1/0', 'portrait/wren/0'});
  });
}
