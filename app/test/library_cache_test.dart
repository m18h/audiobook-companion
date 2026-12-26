import 'package:audiobook_companion/core/db/app_database.dart';
import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late AppDatabase db;

  setUp(() => db = AppDatabase(NativeDatabase.memory()));
  tearDown(() => db.close());

  LibraryBooksCompanion row(String id, String title) =>
      LibraryBooksCompanion.insert(
        bookId: id,
        title: title,
        author: 'A',
        durationMs: 1000,
        seriesName: const Value(null),
        seriesNum: const Value(null),
        coverUpdatedAt: const Value(7),
        updatedAt: 1,
      );

  test('replace is a full swap — removed books disappear', () async {
    await db.replaceLibraryBooks([row('b1', 'One'), row('b2', 'Two')]);
    expect((await db.getLibraryBooks()).map((b) => b.bookId), ['b1', 'b2']);

    await db.replaceLibraryBooks([row('b2', 'Two'), row('b3', 'Three')]);
    final after = await db.getLibraryBooks();
    expect(after.map((b) => b.bookId), ['b3', 'b2']); // title order
    expect(after.every((b) => b.bookId != 'b1'), isTrue);
  });

  test('image assets round-trip and wipeBook clears them', () async {
    await db.upsertImageAsset(ImageAssetsCompanion.insert(
      id: 'i1',
      bookId: 'b1',
      kind: 'chapterArt',
      targetId: 'ch0',
      chapterIdx: 0,
      filePath: '/tmp/a.png',
      cacheKey: 'k1',
      createdAt: 1,
    ));
    expect((await db.imageAsset('b1', 'chapterArt', 'ch0', 0))?.filePath,
        '/tmp/a.png');

    // Same slot, new key → replaces rather than duplicating.
    await db.upsertImageAsset(ImageAssetsCompanion.insert(
      id: 'i1',
      bookId: 'b1',
      kind: 'chapterArt',
      targetId: 'ch0',
      chapterIdx: 0,
      filePath: '/tmp/b.png',
      cacheKey: 'k2',
      createdAt: 2,
    ));
    expect((await db.imageAssetsOf('b1')), hasLength(1));
    expect((await db.imageAsset('b1', 'chapterArt', 'ch0', 0))?.cacheKey, 'k2');

    await db.wipeBook('b1');
    expect(await db.imageAssetsOf('b1'), isEmpty);
  });

  test('rows are title-ordered and clear empties the cache', () async {
    await db.replaceLibraryBooks([row('x', 'Zebra'), row('y', 'Apple')]);
    expect((await db.getLibraryBooks()).first.title, 'Apple');
    await db.clearLibraryBooks();
    expect(await db.getLibraryBooks(), isEmpty);
  });
}
