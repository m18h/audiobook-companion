import 'dart:async';
import 'dart:convert';
import 'dart:math' as math;

import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../core/utils/mock_flags.dart';
import '../../library/data/mock_library.dart';
import '../../settings/application/settings_controller.dart';
import '../domain/book_progress.dart';

part 'progress_controller.g.dart';

/// Per-book listening progress. `furthest` is monotonic: scrubbing backward
/// never re-seals content, and server merges can only advance it.
/// Persisted to prefs (debounced) so it survives restarts.
@Riverpod(keepAlive: true)
class ProgressController extends _$ProgressController {
  static const _key = 'progress.v1';
  Timer? _flush;

  @override
  Map<String, BookProgress> build() {
    ref.onDispose(() => _flush?.cancel());
    if (mockSignedIn) {
      return {
        MockLibrary.saltCartographerId: const BookProgress(
          currentMs: 18500 * 1000, // 05:08:20 — mid chapter 9
          furthestMs: 18500 * 1000,
          updatedAtMs: 1760000000000,
        ),
        // More in flight so the Continue carousel has enough cards to show
        // off the ratchet and the sliding pager in demo mode.
        'bk-under-ninety-bridges': const BookProgress(
          currentMs: 7200 * 1000,
          furthestMs: 7200 * 1000,
          updatedAtMs: 1759900000000,
        ),
        'bk-a-quiet-orbit': const BookProgress(
          currentMs: 1800 * 1000,
          furthestMs: 1800 * 1000,
          updatedAtMs: 1759800000000,
        ),
        'bk-hollow-crown': const BookProgress(
          currentMs: 3600 * 1000,
          furthestMs: 3600 * 1000,
          updatedAtMs: 1759700000000,
        ),
        'bk-cinder-psalm': const BookProgress(
          currentMs: 5400 * 1000,
          furthestMs: 5400 * 1000,
          updatedAtMs: 1759600000000,
        ),
        'bk-winters-dispatch': const BookProgress(
          currentMs: 900 * 1000,
          furthestMs: 900 * 1000,
          updatedAtMs: 1759500000000,
        ),
        'bk-papercut-saints': const BookProgress(
          currentMs: 2700 * 1000,
          furthestMs: 2700 * 1000,
          updatedAtMs: 1759400000000,
        ),
      };
    }
    return _loadFromPrefs();
  }

  Map<String, BookProgress> _loadFromPrefs() {
    try {
      final raw = ref.read(sharedPreferencesProvider).getString(_key);
      if (raw == null) return {};
      final json = jsonDecode(raw) as Map<String, dynamic>;
      return {
        for (final e in json.entries)
          e.key: BookProgress(
            currentMs: (e.value['c'] as num?)?.toInt() ?? 0,
            furthestMs: (e.value['f'] as num?)?.toInt() ?? 0,
            updatedAtMs: (e.value['u'] as num?)?.toInt() ?? 0,
          ),
      };
    } catch (_) {
      return {};
    }
  }

  void _schedulePersist() {
    if (mockSignedIn) return;
    _flush?.cancel();
    _flush = Timer(const Duration(seconds: 2), () {
      final json = {
        for (final e in state.entries)
          e.key: {
            'c': e.value.currentMs,
            'f': e.value.furthestMs,
            'u': e.value.updatedAtMs,
          },
      };
      ref.read(sharedPreferencesProvider).setString(_key, jsonEncode(json));
    });
  }

  BookProgress of(String bookId) => state[bookId] ?? const BookProgress();

  /// Mark-as-read: jump both pointers to the end — unlocks everything and
  /// drops the book from the Continue carousel.
  void markFinished(String bookId, int durationMs) {
    state = {
      ...state,
      bookId: BookProgress(
        currentMs: durationMs,
        furthestMs: durationMs,
        updatedAtMs: DateTime.now().millisecondsSinceEpoch,
      ),
    };
    _schedulePersist();
  }

  /// Mark-as-unread: the one sanctioned break of `furthest` monotonicity —
  /// an explicit restart is supposed to re-seal spoilers.
  void reset(String bookId) {
    state = {
      ...state,
      bookId: BookProgress(
          updatedAtMs: DateTime.now().millisecondsSinceEpoch),
    };
    _schedulePersist();
  }

  void update(String bookId, int positionMs) {
    final prev = of(bookId);
    state = {
      ...state,
      bookId: BookProgress(
        currentMs: positionMs,
        furthestMs: math.max(prev.furthestMs, positionMs),
        updatedAtMs: DateTime.now().millisecondsSinceEpoch,
      ),
    };
    _schedulePersist();
  }

  /// Merge server-side progress (read-only sync): furthest only advances;
  /// current adopts the server value when the book has no local position.
  void mergeServer(
      Map<String, ({int currentMs, int lastUpdateMs})> server) {
    final next = {...state};
    for (final e in server.entries) {
      final prev = next[e.key] ?? const BookProgress();
      next[e.key] = BookProgress(
        currentMs:
            prev.currentMs == 0 ? e.value.currentMs : prev.currentMs,
        furthestMs: math.max(prev.furthestMs, e.value.currentMs),
        updatedAtMs: math.max(prev.updatedAtMs, e.value.lastUpdateMs),
      );
    }
    state = next;
    _schedulePersist();
  }
}

@riverpod
BookProgress bookProgress(Ref ref, String bookId) =>
    ref.watch(progressControllerProvider)[bookId] ?? const BookProgress();
