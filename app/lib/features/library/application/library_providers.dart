import 'dart:async';

import 'package:drift/drift.dart' show Value;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../core/db/app_database.dart';

import '../../../core/abs/abs_api.dart';
import '../../../core/abs/abs_http.dart';
import '../../../core/utils/mock_flags.dart';
import '../../settings/application/settings_controller.dart';
import '../../../core/db/db_provider.dart';
import '../data/abs_book_repository.dart';
import '../data/mock_book_repository.dart';
import '../domain/book.dart';
import '../domain/book_repository.dart';
import '../../player/application/playback_providers.dart';

part 'library_providers.g.dart';

@Riverpod(keepAlive: true)
BookRepository bookRepository(Ref ref) {
  if (mockSignedIn) return MockBookRepository();
  final settings = ref.watch(settingsControllerProvider
      .select((s) => (s.serverUrl, s.libraryId, s.connected)));
  final (serverUrl, libraryId, connected) = settings;
  if (!connected || serverUrl == null) return MockBookRepository();
  return AbsBookRepository(
    ref.watch(absApiProvider),
    baseUrl: normalizeServerUrl(serverUrl),
    libraryId: libraryId,
  );
}

/// Syncs the ABS library listing into the local cache. State is the
/// "syncing" flag (drives pull-to-refresh / future UI).
@Riverpod(keepAlive: true)
class LibrarySync extends _$LibrarySync {
  bool _syncedThisSession = false;

  @override
  bool build() => false;

  /// Fetch the listing from ABS and replace the cache. Safe to call
  /// repeatedly; errors are swallowed when cached rows already exist (the
  /// shelf keeps showing them) and rethrown only on a first-ever sync.
  Future<void> refresh() async {
    if (!ref.mounted) return;
    final settings = ref.read(settingsControllerProvider);
    final lib = settings.libraryId;
    if (mockSignedIn || !settings.connected || lib == null) return;
    final db = ref.read(appDatabaseProvider);
    state = true;
    try {
      final items = await ref.read(absApiProvider).libraryItems(lib);
      await db.replaceLibraryBooks([
        for (final s in items)
          LibraryBooksCompanion.insert(
            bookId: s.id,
            title: s.title,
            author: s.authorName,
            durationMs: s.durationMs,
            seriesName: Value(s.seriesName),
            seriesNum: Value(s.seriesNum),
            coverUpdatedAt: Value(s.updatedAt),
            updatedAt: AppDatabase.now(),
          ),
      ]);
      _syncedThisSession = true;
    } catch (_) {
      if ((await db.getLibraryBooks()).isEmpty) rethrow;
      // Offline with a cache — stale shelf beats an error screen.
    } finally {
      state = false;
    }
  }

  Future<void> ensureFreshOnce() async {
    if (_syncedThisSession) return;
    await refresh();
  }
}

/// Local-first library: cached rows paint immediately, a once-per-session
/// background sync (or pull-to-refresh) reconciles against ABS. First-ever
/// load blocks on the sync so the UI shows a spinner, not an empty shelf.
@riverpod
Stream<List<Book>> allBooks(Ref ref) async* {
  if (mockSignedIn) {
    yield await ref.watch(bookRepositoryProvider).allBooks();
    return;
  }
  final settings = ref.watch(settingsControllerProvider
      .select((s) => (s.serverUrl, s.connected)));
  final (serverUrl, connected) = settings;
  if (!connected || serverUrl == null) {
    yield const [];
    return;
  }
  final db = ref.watch(appDatabaseProvider);
  final sync = ref.read(librarySyncProvider.notifier);
  if ((await db.getLibraryBooks()).isEmpty) {
    await sync.refresh();
  } else {
    unawaited(sync.ensureFreshOnce());
  }
  final base = normalizeServerUrl(serverUrl);
  yield* db.watchLibraryBooks().map((rows) => [
        for (final r in rows)
          Book(
            id: r.bookId,
            title: r.title,
            author: r.author,
            durationMs: r.durationMs,
            seriesName: r.seriesName,
            seriesNum: r.seriesNum,
            coverUrl: AbsApi.coverUrl(base, r.bookId,
                updatedAt: r.coverUpdatedAt),
          ),
      ]);
}

@riverpod
Future<Book?> bookById(Ref ref, String id) async {
  if (mockSignedIn) return ref.watch(bookRepositoryProvider).byId(id);
  final books = await ref.watch(allBooksProvider.future);
  for (final b in books) {
    if (b.id == id) return b;
  }
  // Not in the cache yet (fresh deep link before first sync finishes).
  return ref.watch(bookRepositoryProvider).byId(id);
}

@riverpod
Stream<List<Chapter>> dbChapters(Ref ref, String bookId) =>
    ref.watch(appDatabaseProvider).watchChaptersOf(bookId).map((rows) => [
          for (final r in rows)
            Chapter(
              bookId: r.bookId,
              idx: r.idx,
              title: r.title,
              startMs: r.startMs,
              endMs: r.endMs,
              summary: r.summary,
            ),
        ]);

/// Real books read chapters DB-first (processed rows carry Gemini summaries
/// and update live); ABS metadata is the fallback before processing, and what
/// it said last time when it can't be reached.
@riverpod
Future<List<Chapter>> chaptersOf(Ref ref, String bookId) async {
  if (!mockSignedIn) {
    final rows = ref.watch(dbChaptersProvider(bookId)).value;
    if (rows != null && rows.isNotEmpty) return rows;
  }
  final media = ref.watch(mediaRepositoryProvider);
  try {
    return await ref.watch(bookRepositoryProvider).chaptersOf(bookId);
  } on AbsApiException {
    final saved = await media.savedChapters(bookId);
    if (saved.isEmpty) rethrow;
    return saved;
  }
}
