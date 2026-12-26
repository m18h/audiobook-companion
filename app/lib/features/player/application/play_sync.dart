import 'dart:async';

import 'package:flutter/widgets.dart' show AppLifecycleListener;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:uuid/uuid.dart';

import '../../../core/abs/abs_api.dart';
import '../../../core/abs/abs_dtos.dart';
import '../../../core/abs/abs_http.dart';
import '../../../core/abs/token_controller.dart';
import '../../../core/db/app_database.dart';
import '../../../core/db/db_provider.dart';
import '../../../core/utils/mock_flags.dart';
import '../../settings/application/settings_controller.dart';
import 'playback_providers.dart';
import 'progress_controller.dart';

part 'play_sync.g.dart';

/// Whether listening on this device still has to reach Audiobookshelf.
@riverpod
Stream<bool> unsyncedListening(Ref ref) => ref
    .watch(appDatabaseProvider)
    .watchUnsynced(ref.watch(
        settingsControllerProvider.select((s) => s.userId ?? '')));

class _Sitting {
  _Sitting(this.userId, this.bookId, this.startMs, this.startedAt)
      : positionMs = startMs,
        updatedAt = startedAt;

  final String id = const Uuid().v4();
  final String userId;
  final String bookId;
  final int startMs;
  final int startedAt;
  int positionMs;
  int listenedMs = 0;
  int updatedAt;

  ListeningSessionsCompanion toRow() => ListeningSessionsCompanion.insert(
        id: id,
        userId: userId,
        bookId: bookId,
        startMs: startMs,
        currentMs: positionMs,
        listenedMs: listenedMs,
        startedAt: startedAt,
        updatedAt: updatedAt,
      );
}

/// Offline-first listening sync. Everything is written to this device first
/// and handed to ABS when it can be reached; ABS keeps whichever listening
/// happened last, and so does [ProgressController.mergeServer].
@Riverpod(keepAlive: true)
class PlaySync extends _$PlaySync {
  static const _saveEveryMs = 10 * 1000;
  static const _pushEveryMs = 30 * 1000;
  static const _sittingGapMs = 10 * 60 * 1000;
  static const _retryEvery = Duration(minutes: 1);

  _Sitting? _open;
  Future<void> _saving = Future.value();
  int _savedAt = 0;
  int _pushedAt = 0;

  Future<AbsFailureKind?>? _running;
  bool _again = false;
  bool _pull = false;
  Timer? _retry;

  /// Last time ABS answered; 0 = not since launch, or the last try failed.
  int _reachedAt = 0;

  /// The book being played here: its position is this device's to decide.
  String? playing;

  @override
  void build() {
    ref.onDispose(() => _retry?.cancel());
    if (mockSignedIn) return;
    final lifecycle = AppLifecycleListener(
      onResume: () => unawaited(sync()),
      // Last chance before the system may freeze or kill the app.
      onHide: () => unawaited(sync(pull: false)),
    );
    ref.onDispose(lifecycle.dispose);
    ref.listen(networkProvider, (before, now) {
      // The first reading isn't news; the app syncs at launch anyway.
      if (before?.value != null &&
          now.value != NetworkKind.none &&
          _reachedAt == 0) {
        unawaited(sync());
      }
    });
  }

  String get _userId => ref.read(settingsControllerProvider).userId ?? '';

  /// Note listening in [bookId] up to [positionMs]. [listenedMs] is real
  /// time heard since the last call: 0 for a jump. [now] saves and sends
  /// right away (pause, jump).
  void record(
    String bookId, {
    required int fromMs,
    required int positionMs,
    int listenedMs = 0,
    bool now = false,
  }) {
    if (mockSignedIn) return;
    final at = AppDatabase.now();
    var s = _open;
    if (s == null ||
        s.bookId != bookId ||
        at - s.updatedAt > _sittingGapMs) {
      s = _open = _Sitting(_userId, bookId, fromMs, at);
    }
    s
      ..positionMs = positionMs
      ..listenedMs += listenedMs
      ..updatedAt = at;
    if (now || at - _savedAt >= _saveEveryMs) unawaited(_save());
    if (now || at - _pushedAt >= _pushEveryMs) unawaited(sync(pull: false));
  }

  /// The next listening is a new sitting.
  void closeSitting() {
    unawaited(_save());
    _open = null;
  }

  Future<void> _save() {
    final s = _open;
    if (s == null) return _saving;
    _savedAt = AppDatabase.now();
    final row = s.toRow();
    final db = ref.read(appDatabaseProvider);
    return _saving = _saving.then((_) => db.upsertListeningSession(row));
  }

  /// Mark finished or unread, here and (now or later) on ABS.
  Future<void> mark(
    String bookId, {
    required bool finished,
    required int durationMs,
  }) async {
    final progress = ref.read(progressControllerProvider.notifier);
    finished
        ? progress.markFinished(bookId, durationMs)
        : progress.reset(bookId);
    if (mockSignedIn) return;
    if (_open?.bookId == bookId) closeSitting();
    await ref.read(appDatabaseProvider).putProgressMark(ProgressMark(
          userId: _userId,
          bookId: bookId,
          finished: finished,
          durationMs: durationMs,
          updatedAt: progress.of(bookId).updatedAtMs,
        ));
    unawaited(sync(pull: false));
  }

  /// Exchange listening with ABS. Never throws: returns why it failed, and
  /// tries again by itself.
  Future<AbsFailureKind?> sync({bool pull = true}) {
    _pull |= pull;
    if (_running case final running?) {
      _again = true;
      return running;
    }
    return _running = _syncAll().whenComplete(() => _running = null);
  }

  Future<AbsFailureKind?> _syncAll() async {
    AbsFailureKind? failure;
    do {
      _again = false;
      failure = await _syncOnce();
    } while (_again && failure == null);
    return failure;
  }

  Future<AbsFailureKind?> _syncOnce() async {
    if (mockSignedIn || !ref.mounted) return null;
    await _save();
    if (!ref.mounted ||
        !ref.read(settingsControllerProvider).connected ||
        ref.read(tokenControllerProvider) == null) {
      return null;
    }
    _pushedAt = AppDatabase.now();
    _retry?.cancel();
    // The first contact always reads: that also reveals the server's clock,
    // which stamps everything sent after it.
    final pull = _pull || _reachedAt == 0;
    _pull = false;
    final user = _userId;
    final api = ref.read(absApiProvider);
    final db = ref.read(appDatabaseProvider);
    final deviceId = await _deviceId();
    try {
      final remote = pull ? await api.authorize() : null;
      final marked = await _pushMarks(api, db, user);
      await _pushSessions(api, db, user, deviceId);
      if (!ref.mounted) return null;
      // Read before pushing, so possibly older than what was just sent; the
      // merge keeps the newer side.
      if (remote != null && user == _userId) {
        await mergeFromServer(remote, except: marked);
      }
      _reachedAt = AppDatabase.now();
      return null;
    } on AbsApiException catch (e) {
      _pull |= pull;
      _reachedAt = 0;
      if (ref.mounted) _retry = Timer(_retryEvery, () => unawaited(sync()));
      return e.kind;
    }
  }

  /// Returns the books whose mark ABS took.
  Future<Set<String>> _pushMarks(
      AbsApi api, AppDatabase db, String user) async {
    final taken = <String>{};
    for (final m in await db.progressMarksOf(user)) {
      try {
        final server = await api.mediaProgress(m.bookId);
        final at = m.updatedAt + api.serverClockAheadMs;
        if (server == null || server.lastUpdate <= at) {
          Future<void> send() => api.setFinished(m.bookId,
              finished: m.finished, durationMs: m.durationMs, updatedAt: at);
          await send();
          // ABS stamps a book's first progress with its own clock; saying it
          // again sets our time, or listening after the mark would lose.
          if (server == null) await send();
          taken.add(m.bookId);
        }
        await db.deleteProgressMark(m);
      } on AbsApiException catch (e) {
        switch (e.kind) {
          case AbsFailureKind.notFound: // book deleted on the server
            await db.deleteProgressMark(m);
          case AbsFailureKind.server || AbsFailureKind.invalid:
            break; // this one waits; it must not hold up the others
          case _:
            rethrow;
        }
      }
    }
    return taken;
  }

  Future<void> _pushSessions(
      AbsApi api, AppDatabase db, String user, String deviceId) async {
    while (true) {
      final rows = await db.unsyncedSessions(user);
      if (rows.isEmpty) break;
      final ahead = api.serverClockAheadMs;
      final accepted = await api.syncLocalSessions([
        for (final r in rows)
          AbsLocalSession(
            id: r.id,
            libraryItemId: r.bookId,
            startMs: r.startMs,
            currentMs: r.currentMs,
            listenedMs: r.listenedMs,
            startedAt: r.startedAt + ahead,
            updatedAt: r.updatedAt + ahead,
          ),
      ], deviceId: deviceId);
      var settled = 0;
      for (final r in rows) {
        switch (accepted[r.id]) {
          case true:
            await db.markSessionSynced(r.id, r.updatedAt);
            settled++;
          case false: // book deleted, or no longer allowed: never will be
            await db.deleteSession(r.id);
            settled++;
          case null:
            break;
        }
      }
      if (settled == 0) break;
    }
    await db.pruneSyncedSessions(keepId: _open?.id);
  }

  Future<String> _deviceId() async {
    const key = 'playSync.deviceId';
    final prefs = ref.read(sharedPreferencesProvider);
    final saved = prefs.getString(key);
    if (saved != null) return saved;
    final id = const Uuid().v4();
    await prefs.setString(key, id);
    return id;
  }

  /// Take over newer listening from other devices. Books with a mark still
  /// to send, and those in [except], keep what this device says.
  Future<void> mergeFromServer(
    List<AbsMediaProgress> remote, {
    Set<String> except = const {},
  }) async {
    final marks =
        await ref.read(appDatabaseProvider).progressMarksOf(_userId);
    if (!ref.mounted) return;
    final keep = {...except, for (final m in marks) m.bookId};
    final ahead = ref.read(absApiProvider).serverClockAheadMs;
    ref.read(progressControllerProvider.notifier).mergeServer({
      for (final p in remote)
        if (p.libraryItemId.isNotEmpty && !keep.contains(p.libraryItemId))
          p.libraryItemId: (
            // "Mark as finished" on ABS leaves the position where it was.
            currentMs: p.isFinished ? p.durationMs : p.currentTimeMs,
            lastUpdateMs: p.lastUpdate - ahead,
          ),
    }, playing: playing);
  }

  /// Before playing: did another device go further? Quick or not at all —
  /// pressing play must not wait for a slow or missing server.
  Future<void> catchUp(String bookId) async {
    if (mockSignedIn ||
        _reachedAt == 0 ||
        AppDatabase.now() - _reachedAt < 60 * 1000) {
      return;
    }
    try {
      final p = await ref
          .read(absApiProvider)
          .mediaProgress(bookId)
          .timeout(const Duration(milliseconds: 1500));
      if (p != null) await mergeFromServer([p]);
      _reachedAt = AppDatabase.now();
    } on TimeoutException {
      // Play from the place we know.
    } on AbsApiException {
      _reachedAt = 0;
    }
  }
}
