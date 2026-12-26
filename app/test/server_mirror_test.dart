import 'package:audiobook_companion/core/db/app_database.dart';
import 'package:audiobook_companion/features/pipeline/domain/chapter_plan.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late AppDatabase db;

  setUp(() => db = AppDatabase(NativeDatabase.memory()));
  tearDown(() => db.close());

  JobsCompanion job(String id, String bookId, String state, [int ch = 0]) =>
      JobsCompanion.insert(
        id: id,
        bookId: bookId,
        chapterIdx: ch,
        type: 'downloadFile',
        state: state,
        updatedAt: 1,
      );

  ImageAssetsCompanion image(String id) => ImageAssetsCompanion.insert(
        id: id,
        bookId: 'srv',
        kind: 'chapterArt',
        targetId: 'ch0',
        chapterIdx: 0,
        filePath: '',
        cacheKey: 'k-$id',
        createdAt: 1,
      );

  Future<void> delta({
    required bool full,
    required int rev,
    List<ImageAssetsCompanion> images = const [],
    List<EntityRowsCompanion> entities = const [],
  }) =>
      db.applyServerDelta(
        bookId: 'srv',
        full: full,
        epoch: 'e1',
        rev: rev,
        chapters: const [],
        segments: const [],
        entities: entities,
        versions: const [],
        images: images,
      );

  EntityRowsCompanion entity(String id) => EntityRowsCompanion.insert(
        id: id,
        bookId: 'srv',
        kind: 'character',
        name: id,
        firstHeardMs: 0,
        firstChapterIdx: 0,
        updatedAt: 1,
      );

  test('the local loop never runs or resets server-mirrored jobs', () async {
    await db.upsertCompanionStatus('loc', 'queued');
    await db.insertJobs([job('l1', 'loc', 'pending')]);
    await db.mirrorServerBook(
      bookId: 'srv',
      status: 'processing',
      error: null,
      jobRows: [job('s1', 'srv', 'pending'), job('s2', 'srv', 'running', 1)],
    );

    expect((await db.pendingJobs()).map((j) => j.id), ['l1']);

    await db.resetOrphanedJobs();
    final s2 = (await db.watchJobs('srv').first).singleWhere((j) => j.id == 's2');
    expect(s2.state, 'running');
  });

  test('mirroring replaces the book jobs wholesale', () async {
    await db.mirrorServerBook(
        bookId: 'srv',
        status: 'processing',
        error: null,
        jobRows: [job('a', 'srv', 'pending')]);
    await db.mirrorServerBook(
        bookId: 'srv',
        status: 'ready',
        error: null,
        jobRows: [job('b', 'srv', 'done')]);

    expect((await db.watchJobs('srv').first).map((j) => j.id), ['b']);
    final row = await db.companionBookById('srv');
    expect(row!.processor, kProcessorServer);
    expect(row.status, 'ready');
  });

  test('deltas upsert, full syncs replace, and the cursor advances', () async {
    await db.mirrorServerBook(
        bookId: 'srv', status: 'processing', error: null, jobRows: []);

    await delta(full: true, rev: 3, entities: [entity('wren')]);
    await delta(full: false, rev: 5, entities: [entity('ash')]);
    expect((await db.entitiesOf('srv')).map((e) => e.id).toSet(),
        {'wren', 'ash'});

    await delta(full: true, rev: 9, entities: [entity('ash')]);
    expect((await db.entitiesOf('srv')).map((e) => e.id), ['ash']);

    final row = await db.companionBookById('srv');
    expect((row!.serverEpoch, row.serverRev), ('e1', 9));
  });

  test('a regenerated image slot under a new id replaces the old row',
      () async {
    await db.mirrorServerBook(
        bookId: 'srv', status: 'processing', error: null, jobRows: []);
    await delta(full: false, rev: 1, images: [image('old')]);
    await delta(full: false, rev: 2, images: [image('new')]);

    expect((await db.imageAssetsOf('srv')).map((i) => i.id), ['new']);
  });

  test('v3 → v5 migration keeps existing books and their audio', () async {
    await db.close();
    db = AppDatabase(NativeDatabase.memory(setup: (raw) {
      raw.execute('CREATE TABLE companion_books (book_id TEXT NOT NULL, '
          'status TEXT NOT NULL, error TEXT NULL, '
          'updated_at INTEGER NOT NULL, PRIMARY KEY (book_id))');
      raw.execute("INSERT INTO companion_books VALUES ('b1', 'ready', NULL, 1)");
      raw.execute('CREATE TABLE book_chapters (book_id TEXT NOT NULL, '
          'idx INTEGER NOT NULL, title TEXT NOT NULL, '
          'start_ms INTEGER NOT NULL, end_ms INTEGER NOT NULL, '
          "summary TEXT NOT NULL DEFAULT '', audio_ino TEXT NULL, "
          'PRIMARY KEY (book_id, idx))');
      raw.execute("INSERT INTO book_chapters VALUES "
          "('b1', 0, 'One', 0, 1000, 'Sum.', 'a'), "
          "('b1', 1, 'Two', 1000, 3000, '', 'b'), "
          "('b1', 2, 'Mirrored', 3000, 4000, '', NULL)");
      raw.userVersion = 3;
    }));

    final row = await db.companionBookById('b1');
    expect(row!.processor, kProcessorLocal);
    expect(row.serverRev, 0);
    expect(row.serverEpoch, isNull);
    final chapters = await db.chaptersOf('b1');
    expect(chapters.first.summary, 'Sum.');
    expect(decodeAudioPieces(chapters[1].audio).single.toJson(),
        {'ino': 'b', 'atMs': 1000, 'startMs': 0, 'endMs': 0});
    expect(chapters[2].audio, '[]');
    await db.upsertCompanionStatus('b1', 'queued');
    expect((await db.companionBookById('b1'))!.processor, kProcessorLocal);
  });

  test('v5 → v6 adds offline listening and downloads, keeping the rest',
      () async {
    await db.close();
    db = AppDatabase(NativeDatabase.memory(setup: (raw) {
      raw.execute('CREATE TABLE library_books (book_id TEXT NOT NULL, '
          'title TEXT NOT NULL, author TEXT NOT NULL, '
          'duration_ms INTEGER NOT NULL, series_name TEXT NULL, '
          'series_num INTEGER NULL, cover_updated_at INTEGER NULL, '
          'updated_at INTEGER NOT NULL, PRIMARY KEY (book_id))');
      raw.execute("INSERT INTO library_books VALUES "
          "('b1', 'One', 'A', 1000, NULL, NULL, NULL, 1)");
      raw.userVersion = 5;
    }));
    expect((await db.getLibraryBooks()).single.title, 'One');
    await db.upsertListeningSession(ListeningSessionsCompanion.insert(
      id: 's',
      userId: 'u',
      bookId: 'b1',
      startMs: 0,
      currentMs: 5,
      listenedMs: 5,
      startedAt: 1,
      updatedAt: 2,
    ));
    expect((await db.unsyncedSessions('u')).single.syncedAt, 0);
    await db.putBookMedia('b1', tracksJson: '[]', chaptersJson: '[]');
    expect((await db.bookMediaOf('b1'))!.download, 'none');
    expect(await db.progressMarksOf('u'), isEmpty);
  });
}
