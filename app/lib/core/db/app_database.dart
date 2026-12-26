import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

part 'app_database.g.dart';

/// Companion pipeline status per book (real books only — mock mode never
/// touches the DB). Values mirror [CompanionStatus] names.
class CompanionBooks extends Table {
  TextColumn get bookId => text()();
  TextColumn get status => text()(); // queued|processing|paused|ready|failed
  TextColumn get error => text().nullable()();
  IntColumn get updatedAt => integer()();

  /// Who runs this book's jobs: `local` (this device's pipeline) or
  /// `server` (the Companion server — jobs/content here are a read-only
  /// mirror the local loop never touches).
  TextColumn get processor =>
      text().withDefault(const Constant(kProcessorLocal))();

  /// Server sync cursor: the book's server epoch (changes on wipe) and the
  /// highest row rev already applied.
  TextColumn get serverEpoch => text().nullable()();
  IntColumn get serverRev => integer().withDefault(const Constant(0))();

  @override
  Set<Column> get primaryKey => {bookId};
}

const kProcessorLocal = 'local';
const kProcessorServer = 'server';

/// ABS chapter metadata persisted + Gemini summary once extracted.
class BookChapters extends Table {
  TextColumn get bookId => text()();
  IntColumn get idx => integer()();
  TextColumn get title => text()();
  IntColumn get startMs => integer()();
  IntColumn get endMs => integer()();
  TextColumn get summary => text().withDefault(const Constant(''))();

  /// JSON list of the audio this chapter covers (`AudioPiece`); empty for
  /// chapters mirrored from the Companion server.
  TextColumn get audio => text().withDefault(const Constant('[]'))();

  @override
  Set<Column> get primaryKey => {bookId, idx};
}

/// Whisper output on the global book timeline.
class TranscriptSegments extends Table {
  TextColumn get bookId => text()();
  IntColumn get chapterIdx => integer()();
  IntColumn get startMs => integer()();
  IntColumn get endMs => integer()();
  TextColumn get content => text()();

  @override
  List<Set<Column>> get uniqueKeys => [
    {bookId, chapterIdx, startMs},
  ];
}

/// Extracted characters/places. Timestamps are quote-anchored, never
/// model-guessed. Spoiler gate reads firstHeardMs.
class EntityRows extends Table {
  TextColumn get id => text()();
  TextColumn get bookId => text()();
  TextColumn get kind => text()(); // character|place
  TextColumn get name => text()();
  TextColumn get role => text().withDefault(const Constant(''))();
  IntColumn get firstHeardMs => integer()();
  IntColumn get firstChapterIdx => integer()();
  TextColumn get aliasesJson => text().withDefault(const Constant('[]'))();
  TextColumn get chapterIdxsJson => text().withDefault(const Constant('[]'))();
  IntColumn get updatedAt => integer()();

  @override
  Set<Column> get primaryKey => {id};
}

/// Per-chapter description snapshots — UI shows the newest with
/// asOfChapter ≤ furthest unlocked chapter.
class EntityVersionRows extends Table {
  TextColumn get entityId => text()();
  IntColumn get asOfChapter => integer()();
  TextColumn get descriptor => text()();
  TextColumn get description => text()();

  @override
  Set<Column> get primaryKey => {entityId, asOfChapter};
}

/// The resumable job queue: one row per unit of work, keyed by
/// (book, chapter, type). Orphaned `running` rows reset to `pending` at boot.
class Jobs extends Table {
  TextColumn get id => text()();
  TextColumn get bookId => text()();
  IntColumn get chapterIdx => integer()();
  TextColumn get type =>
      text()(); // downloadFile|transcribeChapter|extractEntities
  TextColumn get state => text()(); // pending|running|done|failed|waitingKey
  IntColumn get attempt => integer().withDefault(const Constant(0))();
  TextColumn get error => text().nullable()();
  IntColumn get updatedAt => integer()();

  @override
  Set<Column> get primaryKey => {id};

  @override
  List<Set<Column>> get uniqueKeys => [
    {bookId, chapterIdx, type},
  ];
}

/// Cached ABS library listing so the shelf paints instantly (and offline);
/// a background sync against the server refreshes it, pull-to-refresh
/// forces one. Covers are rebuilt from the current server URL +
/// [coverUpdatedAt], so a server move doesn't strand stale URLs.
class LibraryBooks extends Table {
  TextColumn get bookId => text()();
  TextColumn get title => text()();
  TextColumn get author => text()();
  IntColumn get durationMs => integer()();
  TextColumn get seriesName => text().nullable()();
  IntColumn get seriesNum => integer().nullable()();
  IntColumn get coverUpdatedAt => integer().nullable()();
  IntColumn get updatedAt => integer()();

  @override
  Set<Column> get primaryKey => {bookId};
}

/// Generated companion art. One row per image; on-device art lives at
/// [filePath] under the book's images directory. Server-processed books
/// mirror rows with an empty [filePath] — the image streams from the
/// Companion server by [id].
class ImageAssets extends Table {
  TextColumn get id => text()();
  TextColumn get bookId => text()();
  TextColumn get kind => text()(); // chapterArt|portrait|placeArt|altLook

  /// Entity id for portraits/places, `ch<N>` for chapter art — never null so
  /// the unique key actually constrains (SQLite treats NULLs as distinct).
  TextColumn get targetId => text()();

  /// Chapter this art belongs to (chapter art) or the chapter its subject is
  /// first heard in — drives the playhead-gated generation order.
  IntColumn get chapterIdx => integer()();
  IntColumn get variantIndex => integer().withDefault(const Constant(0))();
  TextColumn get filePath => text()();

  /// Hash of (prompt, art style, reference-cover set, model, prompt version).
  /// A job whose key already has an asset is a no-op.
  TextColumn get cacheKey => text()();
  IntColumn get createdAt => integer()();

  @override
  Set<Column> get primaryKey => {id};

  @override
  List<Set<Column>> get uniqueKeys => [
    {bookId, kind, targetId, variantIndex},
  ];
}

/// Listening on this device, kept until ABS has it: the offline half of
/// progress sync. One row per sitting, updated while it lasts.
class ListeningSessions extends Table {
  TextColumn get id => text()();

  /// ABS account that listened; another account never uploads it.
  TextColumn get userId => text()();
  TextColumn get bookId => text()();
  IntColumn get startMs => integer()();
  IntColumn get currentMs => integer()();
  IntColumn get listenedMs => integer()();
  IntColumn get startedAt => integer()();
  IntColumn get updatedAt => integer()();

  /// [updatedAt] of the version ABS has; behind it = still to sync.
  IntColumn get syncedAt => integer().withDefault(const Constant(0))();

  @override
  Set<Column> get primaryKey => {id};
}

/// A "finished"/"unread" tap ABS hasn't heard about yet.
class ProgressMarks extends Table {
  TextColumn get userId => text()();
  TextColumn get bookId => text()();
  BoolColumn get finished => boolean()();
  IntColumn get durationMs => integer()();
  IntColumn get updatedAt => integer()();

  @override
  Set<Column> get primaryKey => {userId, bookId};
}

/// What it takes to play a book without asking the server: its audio files
/// and chapters, and whether the files are on this device.
@DataClassName('BookMediaRow')
class BookMedia extends Table {
  TextColumn get bookId => text()();
  TextColumn get tracksJson => text()();
  TextColumn get chaptersJson => text()();

  /// none|wanted|done — `wanted` survives a restart and resumes.
  TextColumn get download => text().withDefault(const Constant('none'))();
  IntColumn get updatedAt => integer()();

  @override
  Set<Column> get primaryKey => {bookId};
}

@DriftDatabase(
  tables: [
    ListeningSessions,
    ProgressMarks,
    BookMedia,
    CompanionBooks,
    BookChapters,
    TranscriptSegments,
    EntityRows,
    EntityVersionRows,
    Jobs,
    LibraryBooks,
    ImageAssets,
  ],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase([QueryExecutor? executor])
    : super(executor ?? driftDatabase(name: 'audiobook_companion'));

  @override
  int get schemaVersion => 6;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onUpgrade: (m, from, to) async {
      if (from < 2) await m.createTable(libraryBooks);
      if (from < 3) await m.createTable(imageAssets);
      if (from < 4) {
        await m.addColumn(companionBooks, companionBooks.processor);
        await m.addColumn(companionBooks, companionBooks.serverEpoch);
        await m.addColumn(companionBooks, companionBooks.serverRev);
      }
      if (from < 5) {
        // A chapter is a list of audio pieces instead of one whole file.
        await m.addColumn(bookChapters, bookChapters.audio);
        await customStatement(
          'UPDATE book_chapters SET audio = json_array(json_object('
          "'ino', audio_ino, 'atMs', start_ms)) WHERE audio_ino IS NOT NULL",
        );
        await m.dropColumn(bookChapters, 'audio_ino');
      }
      if (from < 6) {
        await m.createTable(listeningSessions);
        await m.createTable(progressMarks);
        await m.createTable(bookMedia);
      }
    },
  );

  /// Books whose jobs belong to the Companion server — excluded from every
  /// local-loop query.
  Expression<bool> _isLocalBook(GeneratedColumn<String> bookId) =>
      bookId.isNotInQuery(
        selectOnly(companionBooks)
          ..addColumns([companionBooks.bookId])
          ..where(companionBooks.processor.equals(kProcessorServer)),
      );

  static int now() => DateTime.now().millisecondsSinceEpoch;

  // --- Playback: offline listening + downloads --------------------------------

  /// Leave `syncedAt` absent: only [markSessionSynced] moves it.
  Future<void> upsertListeningSession(ListeningSessionsCompanion s) =>
      into(listeningSessions).insertOnConflictUpdate(s);

  /// Sessions ABS doesn't have in their latest version, newest first.
  Future<List<ListeningSession>> unsyncedSessions(
    String userId, {
    int limit = 50,
  }) =>
      (select(listeningSessions)
            ..where(
              (t) =>
                  t.userId.equals(userId) &
                  t.updatedAt.isBiggerThan(t.syncedAt),
            )
            ..orderBy([(t) => OrderingTerm.desc(t.updatedAt)])
            ..limit(limit))
          .get();

  /// ABS has [updatedAt] of the session; listening since then stays unsynced.
  Future<void> markSessionSynced(String id, int updatedAt) =>
      (update(listeningSessions)..where((t) => t.id.equals(id))).write(
        ListeningSessionsCompanion(syncedAt: Value(updatedAt)),
      );

  Future<void> deleteSession(String id) =>
      (delete(listeningSessions)..where((t) => t.id.equals(id))).go();

  /// Drop synced sessions, except the one still being listened to.
  Future<void> pruneSyncedSessions({String? keepId}) =>
      (delete(listeningSessions)..where(
            (t) =>
                t.updatedAt.isSmallerOrEqual(t.syncedAt) &
                (keepId == null
                    ? const Constant(true)
                    : t.id.equals(keepId).not()),
          ))
          .go();

  Future<void> putProgressMark(ProgressMark mark) =>
      into(progressMarks).insertOnConflictUpdate(mark);

  Future<List<ProgressMark>> progressMarksOf(String userId) =>
      (select(progressMarks)..where((t) => t.userId.equals(userId))).get();

  /// Remove a mark once ABS has it, unless it was tapped again meanwhile.
  Future<void> deleteProgressMark(ProgressMark mark) =>
      (delete(progressMarks)..where(
            (t) =>
                t.userId.equals(mark.userId) &
                t.bookId.equals(mark.bookId) &
                t.updatedAt.equals(mark.updatedAt),
          ))
          .go();

  /// Whether anything still has to reach ABS.
  Stream<bool> watchUnsynced(String userId) => customSelect(
        'SELECT EXISTS(SELECT 1 FROM listening_sessions '
        'WHERE user_id = ?1 AND updated_at > synced_at) '
        'OR EXISTS(SELECT 1 FROM progress_marks WHERE user_id = ?1) AS u',
        variables: [Variable(userId)],
        readsFrom: {listeningSessions, progressMarks},
      ).watchSingle().map((r) => r.read<bool>('u'));

  Future<BookMediaRow?> bookMediaOf(String bookId) => (select(
    bookMedia,
  )..where((t) => t.bookId.equals(bookId))).getSingleOrNull();

  /// Refresh a book's files and chapters; the download state stays.
  Future<void> putBookMedia(
    String bookId, {
    required String tracksJson,
    required String chaptersJson,
  }) =>
      into(bookMedia).insert(
        BookMediaCompanion.insert(
          bookId: bookId,
          tracksJson: tracksJson,
          chaptersJson: chaptersJson,
          updatedAt: now(),
        ),
        onConflict: DoUpdate(
          (_) => BookMediaCompanion(
            tracksJson: Value(tracksJson),
            chaptersJson: Value(chaptersJson),
            updatedAt: Value(now()),
          ),
        ),
      );

  Future<void> setDownload(String bookId, String state) =>
      (update(bookMedia)..where((t) => t.bookId.equals(bookId))).write(
        BookMediaCompanion(download: Value(state), updatedAt: Value(now())),
      );

  /// The longest-waiting download.
  Future<String?> nextWantedDownload() async =>
      (await (select(bookMedia)
                ..where((t) => t.download.equals('wanted'))
                ..orderBy([(t) => OrderingTerm(expression: t.updatedAt)])
                ..limit(1))
              .getSingleOrNull())
          ?.bookId;

  Stream<List<BookMediaRow>> watchDownloadedMedia() =>
      (select(bookMedia)..where((t) => t.download.equals('done'))).watch();

  /// bookId → download state, for books wanted or on this device.
  Stream<Map<String, String>> watchDownloads() =>
      (select(bookMedia)..where((t) => t.download.equals('none').not()))
          .watch()
          .map((rows) => {for (final r in rows) r.bookId: r.download});

  // --- Image assets ----------------------------------------------------------

  Stream<List<ImageAsset>> watchImageAssets(String bookId) =>
      (select(imageAssets)..where((t) => t.bookId.equals(bookId))).watch();

  Future<List<ImageAsset>> imageAssetsOf(String bookId) =>
      (select(imageAssets)..where((t) => t.bookId.equals(bookId))).get();

  Future<ImageAsset?> imageAsset(
    String bookId,
    String kind,
    String targetId,
    int variantIndex,
  ) =>
      (select(imageAssets)..where(
            (t) =>
                t.bookId.equals(bookId) &
                t.kind.equals(kind) &
                t.targetId.equals(targetId) &
                t.variantIndex.equals(variantIndex),
          ))
          .getSingleOrNull();

  Future<void> upsertImageAsset(ImageAssetsCompanion row) =>
      into(imageAssets).insertOnConflictUpdate(row);

  Future<void> clearImageAssets(String bookId) =>
      (delete(imageAssets)..where((t) => t.bookId.equals(bookId))).go();

  /// Re-arm every job of one type for a book (the "Images only" re-run).
  Future<void> resetJobsOfType(String bookId, String type) =>
      (update(
        jobs,
      )..where((t) => t.bookId.equals(bookId) & t.type.equals(type))).write(
        JobsCompanion(
          state: const Value('pending'),
          attempt: const Value(0),
          error: const Value(null),
          updatedAt: Value(now()),
        ),
      );

  // --- Library cache ---------------------------------------------------------

  Stream<List<LibraryBook>> watchLibraryBooks() => (select(
    libraryBooks,
  )..orderBy([(t) => OrderingTerm.asc(t.title)])).watch();

  Future<List<LibraryBook>> getLibraryBooks() =>
      (select(libraryBooks)..orderBy([(t) => OrderingTerm.asc(t.title)])).get();

  Future<LibraryBook?> libraryBookById(String id) => (select(
    libraryBooks,
  )..where((t) => t.bookId.equals(id))).getSingleOrNull();

  /// All cached books sharing a series (image style references: a series'
  /// art direction is consistent, so sibling covers inform generated art).
  Future<List<LibraryBook>> libraryBooksInSeries(String seriesName) => (select(
    libraryBooks,
  )..where((t) => t.seriesName.equals(seriesName))).get();

  /// Full replace in one transaction — removed/renamed books disappear too.
  Future<void> replaceLibraryBooks(List<LibraryBooksCompanion> rows) =>
      transaction(() async {
        await delete(libraryBooks).go();
        await batch((b) => b.insertAll(libraryBooks, rows));
      });

  Future<void> clearLibraryBooks() => delete(libraryBooks).go();

  // --- Companion books -------------------------------------------------------

  Stream<CompanionBook?> watchCompanionBook(String bookId) => (select(
    companionBooks,
  )..where((t) => t.bookId.equals(bookId))).watchSingleOrNull();

  Future<CompanionBook?> companionBookById(String bookId) => (select(
    companionBooks,
  )..where((t) => t.bookId.equals(bookId))).getSingleOrNull();

  Stream<List<CompanionBook>> watchAllCompanionBooks() =>
      select(companionBooks).watch();

  /// Status write that leaves [CompanionBooks.processor] and the sync
  /// cursor untouched (new rows default to `local`).
  Future<void> upsertCompanionStatus(
    String bookId,
    String status, {
    String? error,
  }) => into(companionBooks).insertOnConflictUpdate(
    CompanionBooksCompanion(
      bookId: Value(bookId),
      status: Value(status),
      error: Value(error),
      updatedAt: Value(now()),
    ),
  );

  // --- Server mirror ---------------------------------------------------------

  /// Now connected without a Companion server: mirrors still queued/processing
  /// can never settle, so drop them (finished mirrors keep their text).
  Future<void> forgetActiveServerBooks() async {
    final rows =
        await (select(companionBooks)..where(
              (t) =>
                  t.processor.equals(kProcessorServer) &
                  t.status.isIn(['queued', 'processing']),
            ))
            .get();
    for (final r in rows) {
      await wipeBook(r.bookId);
    }
  }

  /// Mirror one server book's status + jobs. Jobs are replaced wholesale —
  /// the server owns them.
  Future<void> mirrorServerBook({
    required String bookId,
    required String status,
    required String? error,
    required List<JobsCompanion> jobRows,
  }) => transaction(() async {
    await into(companionBooks).insertOnConflictUpdate(
      CompanionBooksCompanion(
        bookId: Value(bookId),
        status: Value(status),
        error: Value(error),
        processor: const Value(kProcessorServer),
        updatedAt: Value(now()),
      ),
    );
    await (delete(jobs)..where((t) => t.bookId.equals(bookId))).go();
    await batch((b) => b.insertAll(jobs, jobRows));
  });

  /// Apply one companion delta from the server. [full] replaces every
  /// companion row of the book; otherwise rows upsert by their natural keys.
  Future<void> applyServerDelta({
    required String bookId,
    required bool full,
    required String epoch,
    required int rev,
    required List<BookChaptersCompanion> chapters,
    required List<TranscriptSegmentsCompanion> segments,
    required List<EntityRowsCompanion> entities,
    required List<EntityVersionRowsCompanion> versions,
    required List<ImageAssetsCompanion> images,
  }) => transaction(() async {
    if (full) await _deleteCompanionContent(bookId);
    await batch((b) {
      b.insertAllOnConflictUpdate(bookChapters, chapters);
      b.insertAll(
        transcriptSegments,
        segments,
        mode: InsertMode.insertOrReplace,
      );
      b.insertAllOnConflictUpdate(entityRows, entities);
      b.insertAllOnConflictUpdate(entityVersionRows, versions);
    });
    for (final img in images) {
      // A regenerated slot arrives under a new id — clear the slot
      // first so the (book, kind, target, variant) key never collides.
      await (delete(imageAssets)..where(
            (t) =>
                t.bookId.equals(bookId) &
                t.kind.equals(img.kind.value) &
                t.targetId.equals(img.targetId.value) &
                t.variantIndex.equals(
                  img.variantIndex.present ? img.variantIndex.value : 0,
                ),
          ))
          .go();
      await into(imageAssets).insert(img);
    }
    await (update(companionBooks)..where((t) => t.bookId.equals(bookId))).write(
      CompanionBooksCompanion(serverEpoch: Value(epoch), serverRev: Value(rev)),
    );
  });

  // --- Chapters --------------------------------------------------------------

  Future<List<BookChapter>> chaptersOf(String bookId) =>
      (select(bookChapters)
            ..where((t) => t.bookId.equals(bookId))
            ..orderBy([(t) => OrderingTerm.asc(t.idx)]))
          .get();

  Stream<List<BookChapter>> watchChaptersOf(String bookId) =>
      (select(bookChapters)
            ..where((t) => t.bookId.equals(bookId))
            ..orderBy([(t) => OrderingTerm.asc(t.idx)]))
          .watch();

  Future<void> insertChapters(List<BookChaptersCompanion> rows) =>
      batch((b) => b.insertAllOnConflictUpdate(bookChapters, rows));

  Future<void> setChapterSummary(String bookId, int idx, String summary) =>
      (update(bookChapters)
            ..where((t) => t.bookId.equals(bookId) & t.idx.equals(idx)))
          .write(BookChaptersCompanion(summary: Value(summary)));

  // --- Transcript ------------------------------------------------------------

  Future<void> insertSegments(List<TranscriptSegmentsCompanion> rows) => batch(
    (b) =>
        b.insertAll(transcriptSegments, rows, mode: InsertMode.insertOrReplace),
  );

  Future<List<TranscriptSegment>> segmentsOfChapter(
    String bookId,
    int chapterIdx,
  ) =>
      (select(transcriptSegments)
            ..where(
              (t) => t.bookId.equals(bookId) & t.chapterIdx.equals(chapterIdx),
            )
            ..orderBy([(t) => OrderingTerm.asc(t.startMs)]))
          .get();

  Future<List<TranscriptSegment>> segmentsAround(
    String bookId,
    int fromMs,
    int toMs,
  ) =>
      (select(transcriptSegments)
            ..where(
              (t) =>
                  t.bookId.equals(bookId) &
                  t.startMs.isBiggerOrEqualValue(fromMs) &
                  t.startMs.isSmallerThanValue(toMs),
            )
            ..orderBy([(t) => OrderingTerm.asc(t.startMs)]))
          .get();

  // --- Entities --------------------------------------------------------------

  Stream<List<EntityRow>> watchEntities(String bookId) =>
      (select(entityRows)..where((t) => t.bookId.equals(bookId))).watch();

  Future<List<EntityRow>> entitiesOf(String bookId) =>
      (select(entityRows)..where((t) => t.bookId.equals(bookId))).get();

  Future<void> upsertEntity(EntityRowsCompanion row) =>
      into(entityRows).insertOnConflictUpdate(row);

  Future<List<EntityVersionRow>> versionsOf(String entityId) => (select(
    entityVersionRows,
  )..where((t) => t.entityId.equals(entityId))).get();

  Future<List<EntityVersionRow>> versionsForBook(String bookId) async {
    final ids = (await entitiesOf(bookId)).map((e) => e.id).toList();
    if (ids.isEmpty) return const [];
    return (select(
      entityVersionRows,
    )..where((t) => t.entityId.isIn(ids))).get();
  }

  Future<void> upsertVersion(EntityVersionRowsCompanion row) =>
      into(entityVersionRows).insertOnConflictUpdate(row);

  // --- Jobs ------------------------------------------------------------------

  Stream<List<Job>> watchJobs(String bookId) =>
      (select(jobs)..where((t) => t.bookId.equals(bookId))).watch();

  Stream<List<Job>> watchAllJobs() => select(jobs).watch();

  /// Runnable LOCAL jobs (server-mirrored books never reach the local loop).
  Future<List<Job>> pendingJobs() =>
      (select(jobs)
            ..where(
              (t) =>
                  t.state.isIn(['pending', 'waitingKey']) &
                  _isLocalBook(t.bookId),
            )
            ..orderBy([
              (t) => OrderingTerm.asc(t.chapterIdx),
              (t) => OrderingTerm.asc(t.updatedAt),
            ]))
          .get();

  Future<void> insertJobs(List<JobsCompanion> rows) =>
      batch((b) => b.insertAll(jobs, rows, mode: InsertMode.insertOrIgnore));

  Future<void> setJobState(
    String id,
    String state, {
    String? error,
    int? attempt,
  }) => (update(jobs)..where((t) => t.id.equals(id))).write(
    JobsCompanion(
      state: Value(state),
      error: Value(error),
      attempt: attempt == null ? const Value.absent() : Value(attempt),
      updatedAt: Value(now()),
    ),
  );

  /// Terminal failure of [job]. Its chapter's [dependentTypes] still waiting
  /// to run can now never start, so they fail too (with [blockedError]) —
  /// left pending they would keep the book in `processing` forever.
  /// `resetFailedJobs` re-arms the whole chain on the next launch.
  Future<void> failJob(
    Job job,
    String error, {
    int? attempt,
    required List<String> dependentTypes,
    required String blockedError,
  }) => transaction(() async {
    await setJobState(job.id, 'failed', error: error, attempt: attempt);
    if (dependentTypes.isEmpty) return;
    await (update(jobs)..where(
          (t) =>
              t.bookId.equals(job.bookId) &
              t.chapterIdx.equals(job.chapterIdx) &
              t.type.isIn(dependentTypes) &
              t.state.isIn(['pending', 'waitingKey']),
        ))
        .write(
          JobsCompanion(
            state: const Value('failed'),
            error: Value(blockedError),
            updatedAt: Value(now()),
          ),
        );
  });

  /// Crash recovery: anything left `running` goes back to `pending`.
  Future<void> resetOrphanedJobs() =>
      (update(jobs)
            ..where((t) => t.state.equals('running') & _isLocalBook(t.bookId)))
          .write(
            JobsCompanion(
              state: const Value('pending'),
              updatedAt: Value(now()),
            ),
          );

  /// Fresh-launch recovery: failed jobs get a clean retry budget (a new app
  /// start often means an updated app or changed conditions). Books stuck in
  /// `failed` go back to `queued`. With [bookId], only that book (Retry).
  Future<void> resetFailedJobs({String? bookId}) async {
    await (update(
      jobs,
    )..where(
          (t) =>
              t.state.equals('failed') &
              _isLocalBook(t.bookId) &
              (bookId == null ? const Constant(true) : t.bookId.equals(bookId)),
        ))
        .write(
      JobsCompanion(
        state: const Value('pending'),
        attempt: const Value(0),
        updatedAt: Value(now()),
      ),
    );
    await (update(companionBooks)..where(
          (t) =>
              t.status.equals('failed') &
              t.processor.equals(kProcessorLocal) &
              (bookId == null ? const Constant(true) : t.bookId.equals(bookId)),
        ))
        .write(
          CompanionBooksCompanion(
            status: const Value('queued'),
            updatedAt: Value(now()),
          ),
        );
  }

  /// Full wipe of a book's companion data (Re-Process).
  Future<void> wipeBook(String bookId) => transaction(() async {
    await _deleteCompanionContent(bookId);
    await (delete(jobs)..where((t) => t.bookId.equals(bookId))).go();
    await (delete(companionBooks)..where((t) => t.bookId.equals(bookId))).go();
  });

  /// Chapters, transcript, entities (+versions) and image rows — rows only;
  /// on-device image files are the caller's to delete.
  Future<void> _deleteCompanionContent(String bookId) async {
    final entityIds = (await entitiesOf(bookId)).map((e) => e.id).toList();
    if (entityIds.isNotEmpty) {
      await (delete(
        entityVersionRows,
      )..where((t) => t.entityId.isIn(entityIds))).go();
    }
    await (delete(entityRows)..where((t) => t.bookId.equals(bookId))).go();
    await (delete(
      transcriptSegments,
    )..where((t) => t.bookId.equals(bookId))).go();
    await (delete(bookChapters)..where((t) => t.bookId.equals(bookId))).go();
    await (delete(imageAssets)..where((t) => t.bookId.equals(bookId))).go();
  }
}
