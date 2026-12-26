import 'dart:async';
import 'dart:io';

import 'package:dio/dio.dart' show CancelToken, DioException;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../app/toast.dart';
import '../../../core/abs/abs_api.dart';
import '../../../core/abs/abs_http.dart';
import '../../../core/db/db_provider.dart';
import '../../../core/platform/pipeline_notifications.dart';
import '../../../core/utils/mock_flags.dart';
import '../../settings/application/settings_controller.dart';
import '../data/media_repository.dart';
import 'playback_providers.dart';

part 'download_controller.g.dart';

/// bookId → [kDownloadWanted] or [kDownloadDone].
@riverpod
Stream<Map<String, String>> downloads(Ref ref) =>
    ref.watch(appDatabaseProvider).watchDownloads();

/// Books and bytes downloaded for offline listening.
@riverpod
Stream<({int books, int bytes})> downloadedSize(Ref ref) =>
    ref.watch(appDatabaseProvider).watchDownloadedMedia().map((rows) => (
          books: rows.length,
          bytes: rows.fold(0, (sum, r) => sum + downloadBytes(r.tracksJson)),
        ));

/// Downloads books for offline listening, one at a time. The state is the
/// running download's progress; which books are wanted lives in the database,
/// so an interrupted download continues where it stopped.
///
/// Uses the app's own HTTP client rather than a system download service: those
/// write the request headers, and so the access token, to plain storage.
@Riverpod(keepAlive: true)
class DownloadController extends _$DownloadController {
  static const _holder = 'download';
  static const _retryEvery = Duration(seconds: 30);

  bool _running = false;
  CancelToken? _cancel;
  Timer? _retry;

  @override
  ({String bookId, double progress})? build() {
    ref.onDispose(() {
      _retry?.cancel();
      _cancel?.cancel();
    });
    if (mockSignedIn) return null;
    ref.listen(networkProvider, (_, _) => _conditionsChanged());
    ref.listen(
        settingsControllerProvider
            .select((s) => (s.downloadOnWifiOnly, s.connected)),
        (_, _) => _conditionsChanged());
    Future.microtask(_run);
    return null;
  }

  bool get _allowed {
    final s = ref.read(settingsControllerProvider);
    if (!s.connected) return false;
    return switch (ref.read(networkProvider).value) {
      NetworkKind.none => false,
      NetworkKind.metered => !s.downloadOnWifiOnly,
      // Unknown (no reading yet, or the platform can't tell): try.
      NetworkKind.unmetered || null => true,
    };
  }

  void _conditionsChanged() {
    if (_allowed) {
      unawaited(_run());
    } else {
      _cancel?.cancel();
    }
  }

  Future<void> start(String bookId) async {
    final toasts = ref.read(toastControllerProvider.notifier);
    unawaited(PipelineNotifications.ensurePermission());
    try {
      await ref.read(mediaRepositoryProvider).refresh(bookId);
    } on AbsApiException catch (e) {
      toasts.show(e.message);
      return;
    }
    await ref.read(appDatabaseProvider).setDownload(bookId, kDownloadWanted);
    if (!_allowed) toasts.show('Downloads when you’re on Wi-Fi');
    unawaited(_run());
  }

  /// Cancel a download, or delete a finished one.
  Future<void> remove(String bookId) async {
    await ref.read(appDatabaseProvider).setDownload(bookId, kDownloadNone);
    if (state?.bookId == bookId) _cancel?.cancel();
    await ref.read(mediaRepositoryProvider).deleteFiles(bookId);
  }

  Future<void> _run() async {
    if (_running) return;
    _running = true;
    _retry?.cancel();
    final db = ref.read(appDatabaseProvider);
    try {
      while (ref.mounted && _allowed) {
        final bookId = await db.nextWantedDownload();
        if (bookId == null || !ref.mounted) break;
        await PipelineNotifications.startKeepAlive(
            holder: _holder, text: 'Downloading a book');
        await _download(bookId);
      }
    } on AbsApiException {
      // Server away or token trouble: still wanted, try again shortly.
      if (ref.mounted) _retry = Timer(_retryEvery, () => unawaited(_run()));
    } finally {
      _running = false;
      await PipelineNotifications.stopKeepAlive(holder: _holder);
      if (ref.mounted) state = null;
    }
  }

  Future<void> _download(String bookId) async {
    final db = ref.read(appDatabaseProvider);
    final media = ref.read(mediaRepositoryProvider);
    final api = ref.read(absApiProvider);
    final toasts = ref.read(toastControllerProvider.notifier);
    final cancel = _cancel = CancelToken();
    state = (bookId: bookId, progress: 0);
    try {
      final tracks = await media.refresh(bookId);
      final total = tracks.fold(0, (sum, t) => sum + t.sizeBytes);
      var before = 0;
      for (final t in tracks) {
        final file = await media.fileFor(bookId, t);
        if (!file.existsSync()) {
          final part = media.partFor(file);
          var shown = DateTime(0);
          await api.downloadResumable(bookId, t.ino, part, cancel: cancel,
              onProgress: (received) {
            final now = DateTime.now();
            if (total == 0 ||
                !ref.mounted ||
                now.difference(shown).inMilliseconds < 250) {
              return;
            }
            shown = now;
            state = (bookId: bookId, progress: (before + received) / total);
          });
          await part.rename(file.path);
        }
        before += t.sizeBytes;
      }
      if (cancel.isCancelled) return;
      await db.setDownload(bookId, kDownloadDone);
      toasts.show('Downloaded — plays without a connection');
    } on DioException {
      // Cancelled: removed, or the connection isn't allowed any more.
    } on FileSystemException {
      await _giveUp(bookId, 'Couldn’t save the book. Is there enough space?');
    } on AbsApiException catch (e) {
      if (e.kind != AbsFailureKind.notFound) rethrow;
      await _giveUp(bookId, 'This book is no longer on the server.');
    }
  }

  Future<void> _giveUp(String bookId, String why) async {
    await remove(bookId);
    ref.read(toastControllerProvider.notifier).show(why);
  }
}
