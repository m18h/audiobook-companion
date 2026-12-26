import 'dart:async';
import 'dart:convert';

import 'package:drift/drift.dart' show Value;
import 'package:flutter/foundation.dart' show debugPrint;
import 'package:flutter/widgets.dart' show AppLifecycleListener;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../core/db/app_database.dart';
import '../../../core/db/db_provider.dart';
import '../../../core/companion/companion_api.dart';
import '../../../core/platform/pipeline_notifications.dart';
import '../../../core/utils/mock_flags.dart';
import '../../player/application/playback_providers.dart';
import '../../settings/application/settings_controller.dart';
import 'pipeline_service.dart';

part 'server_sync.g.dart';

/// What the app knows about the Companion server's queue.
class ServerQueueState {
  const ServerQueueState({
    this.reachable,
    this.paused = false,
    this.activity,
    this.transcriber,
    this.geminiConfigured = true,
  });

  /// null until the first poll answers (or fails).
  final bool? reachable;
  final bool paused;
  final String? activity;
  final String? transcriber;
  final bool geminiConfigured;

  ServerQueueState copyWith({
    bool? reachable,
    bool? paused,
    String? activity,
    bool clearActivity = false,
    String? transcriber,
    bool? geminiConfigured,
  }) =>
      ServerQueueState(
        reachable: reachable ?? this.reachable,
        paused: paused ?? this.paused,
        activity: clearActivity ? null : activity ?? this.activity,
        transcriber: transcriber ?? this.transcriber,
        geminiConfigured: geminiConfigured ?? this.geminiConfigured,
      );
}

/// Mirrors the Companion server into Drift so every existing reactive query
/// (queue, badges, entities, art) works unchanged: server books land as
/// `processor = server` companion rows with their jobs replaced wholesale,
/// and companion content arrives as rev-based deltas.
///
/// Content is book-level and NOT spoiler-gated on the wire — the gate stays
/// in this app's repository layer, exactly as for on-device processing.
///
/// Polls `/companion/status` every [_activeEvery] while server work is in flight,
/// [_idleEvery] otherwise; stops while the app is backgrounded.
@Riverpod(keepAlive: true)
class ServerSync extends _$ServerSync {
  static const _activeEvery = Duration(seconds: 4);
  static const _idleEvery = Duration(minutes: 2);
  static const _retryEvery = Duration(seconds: 30);

  Timer? _timer;
  bool _ticking = false;
  bool _rerun = false;
  bool _foreground = true;
  AppLifecycleListener? _lifecycle;

  @override
  ServerQueueState build() {
    final api = ref.watch(companionApiProvider);
    final connected =
        ref.watch(settingsControllerProvider.select((s) => s.connected));
    ref.onDispose(() {
      _timer?.cancel();
      _lifecycle?.dispose();
    });
    if (api == null || !connected || mockSignedIn) {
      return const ServerQueueState();
    }
    _lifecycle = AppLifecycleListener(
      onResume: () {
        _foreground = true;
        kick();
      },
      onHide: () {
        _foreground = false;
        _timer?.cancel();
      },
    );
    ref.listen(networkProvider, (before, now) {
      if (before?.value == NetworkKind.none && now.value != before?.value) {
        kick();
      }
    });
    _schedule(Duration.zero);
    return const ServerQueueState();
  }

  /// Poll now (after an enqueue, a pause flip, or app resume).
  void kick() {
    if (_ticking) {
      _rerun = true;
      return;
    }
    _schedule(Duration.zero);
  }

  Future<void> setPaused(bool paused) async {
    final api = ref.read(companionApiProvider);
    if (api == null) return;
    final now = await api.setPaused(paused);
    if (ref.mounted) state = state.copyWith(paused: now);
  }

  void _schedule(Duration delay) {
    _timer?.cancel();
    if (!_foreground) return;
    _timer = Timer(delay, _tick);
  }

  Future<void> _tick() async {
    final api = ref.read(companionApiProvider);
    if (api == null || _ticking) return;
    _ticking = true;
    var next = _idleEvery;
    try {
      final status = await api.status();
      if (!ref.mounted) return;
      state = state.copyWith(
        reachable: true,
        paused: status.paused,
        activity: status.activity,
        clearActivity: status.activity == null,
        transcriber: status.transcriber,
        geminiConfigured: status.geminiConfigured,
      );
      if (await _apply(api, status)) next = _activeEvery;
    } on CompanionUnreachable catch (e) {
      debugPrint('[server] unreachable: ${e.message}');
      if (ref.mounted) {
        state = state.copyWith(reachable: false, clearActivity: true);
      }
      next = _retryEvery;
    } catch (e) {
      debugPrint('[server] sync failed: $e');
      next = _retryEvery;
    } finally {
      _ticking = false;
      if (ref.mounted) _schedule(_rerun ? Duration.zero : next);
      _rerun = false;
    }
  }

  /// Mirror statuses/jobs, then pull content for books whose cursor moved.
  /// Returns whether the server has work in flight.
  Future<bool> _apply(CompanionApi api, ServerStatus status) async {
    final db = ref.read(appDatabaseProvider);
    final local = {
      for (final r in await db.watchAllCompanionBooks().first) r.bookId: r,
    };
    final onServer = <String>{};
    var active = false;
    final stale = <(String, CompanionBook?)>[];

    for (final b in status.books) {
      onServer.add(b.bookId);
      final row = local[b.bookId];
      // This device owns the book (processed or processing locally).
      if (row != null && row.processor == kProcessorLocal) continue;
      await db.mirrorServerBook(
        bookId: b.bookId,
        status: b.status,
        error: b.error,
        jobRows: [
          for (final j in b.jobs)
            JobsCompanion.insert(
              id: j.id,
              bookId: b.bookId,
              chapterIdx: j.chapterIdx,
              type: j.type,
              state: j.state,
              attempt: Value(j.attempt),
              error: Value(j.error),
              updatedAt: j.updatedAt,
            ),
        ],
      );
      // Only transitions this device watched happen — a fresh install
      // mirroring an already-ready library must not notify every book.
      if (row != null && shouldNotifySettle(row.status, b.status)) {
        final title =
            (await db.libraryBookById(b.bookId))?.title ?? 'Your book';
        await (b.status == 'failed'
            ? PipelineNotifications.showBookFailed(title)
            : PipelineNotifications.showBookReady(title));
      }
      if (b.isActive) active = true;
      if (row?.serverEpoch != b.epoch || (row?.serverRev ?? 0) < b.rev) {
        stale.add((b.bookId, row));
      }
    }

    // The server forgot a book (its database was reset): drop the mirror.
    for (final r in local.values) {
      if (r.processor == kProcessorServer && !onServer.contains(r.bookId)) {
        await db.wipeBook(r.bookId);
      }
    }

    for (final (bookId, row) in stale) {
      await _pull(api, db, bookId, row);
    }
    return active;
  }

  Future<void> _pull(CompanionApi api, AppDatabase db, String bookId,
      CompanionBook? row) async {
    final delta = await api.companion(bookId,
        epoch: row?.serverEpoch, since: row?.serverRev);
    final now = AppDatabase.now();
    await db.applyServerDelta(
      bookId: bookId,
      full: delta.full,
      epoch: delta.epoch,
      rev: delta.rev,
      chapters: [
        for (final c in delta.chapters)
          BookChaptersCompanion.insert(
            bookId: bookId,
            idx: rowInt(c, 'idx'),
            title: rowStr(c, 'title'),
            startMs: rowInt(c, 'startMs'),
            endMs: rowInt(c, 'endMs'),
            summary: Value(rowStr(c, 'summary')),
          ),
      ],
      segments: [
        for (final s in delta.segments)
          TranscriptSegmentsCompanion.insert(
            bookId: bookId,
            chapterIdx: rowInt(s, 'chapterIdx'),
            startMs: rowInt(s, 'startMs'),
            endMs: rowInt(s, 'endMs'),
            content: rowStr(s, 'text'),
          ),
      ],
      entities: [
        for (final e in delta.entities)
          EntityRowsCompanion.insert(
            id: rowStr(e, 'id'),
            bookId: bookId,
            kind: _entityKind(rowStr(e, 'kind')),
            name: rowStr(e, 'name'),
            role: Value(rowStr(e, 'role')),
            firstHeardMs: rowInt(e, 'firstHeardMs'),
            firstChapterIdx: rowInt(e, 'firstChapterIdx'),
            aliasesJson: Value(jsonEncode(rowList<String>(e, 'aliases'))),
            chapterIdxsJson:
                Value(jsonEncode(rowList<int>(e, 'chapterIdxs'))),
            updatedAt: now,
          ),
      ],
      versions: [
        for (final v in delta.versions)
          EntityVersionRowsCompanion.insert(
            entityId: rowStr(v, 'entityId'),
            asOfChapter: rowInt(v, 'asOfChapter'),
            descriptor: rowStr(v, 'descriptor'),
            description: rowStr(v, 'description'),
          ),
      ],
      images: [
        for (final i in delta.images)
          ImageAssetsCompanion.insert(
            id: rowStr(i, 'id'),
            bookId: bookId,
            kind: rowStr(i, 'kind'),
            targetId: rowStr(i, 'targetId'),
            chapterIdx: rowInt(i, 'chapterIdx'),
            variantIndex: Value(rowInt(i, 'variantIndex')),
            // Empty path = streamed from the server by id (CompanionArt).
            filePath: '',
            cacheKey: rowStr(i, 'cacheKey'),
            createdAt: now,
          ),
      ],
    );
  }

  static String _entityKind(String kind) => kind == 'character' ||
          kind == 'place'
      ? kind
      : throw CompanionApiException('Unknown entity kind "$kind"');
}
