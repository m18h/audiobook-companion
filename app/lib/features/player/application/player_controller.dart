import 'dart:async';
import 'dart:math' as math;

import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../app/toast.dart';
import '../../../core/utils/mock_flags.dart';
import '../../entities/application/companion_providers.dart';
import '../../library/application/library_providers.dart';
import '../../library/data/mock_library.dart';
import '../../settings/application/settings_controller.dart';
import '../domain/player_state.dart';
import 'progress_controller.dart';

part 'player_controller.g.dart';

/// Mock playback engine: a ticker advancing position by `speed`, exactly like
/// the prototype. Swapped for just_audio + audio_service when real audio lands.
@Riverpod(keepAlive: true)
class PlayerController extends _$PlayerController {
  Timer? _timer;
  static const _tick = Duration(milliseconds: 500);

  @override
  PlayerState build() {
    ref.onDispose(_stopTicker);
    final bookId = mockSignedIn
        ? MockLibrary.saltCartographerId
        : ref.read(settingsControllerProvider).lastBookId;
    if (bookId == null) return const PlayerState();
    final progress = ref.read(progressControllerProvider.notifier).of(bookId);
    return PlayerState(bookId: bookId, positionMs: progress.currentMs);
  }

  /// Null while the book's metadata hasn't loaded (async repo) — treat as
  /// "unknown", never clamp against it.
  int? _durationOf(String bookId) {
    final d = ref.read(bookByIdProvider(bookId)).value?.durationMs;
    return (d == null || d <= 0) ? null : d;
  }

  // --- Transport -------------------------------------------------------------

  void loadBook(String bookId, {int? positionMs, bool autoplay = false}) {
    _stopTicker();
    final progress = ref.read(progressControllerProvider.notifier).of(bookId);
    state = state.copyWith(
      bookId: bookId,
      positionMs: positionMs ?? progress.currentMs,
      playing: false,
    );
    ref.read(settingsControllerProvider.notifier).setLastBookId(bookId);
    if (positionMs != null) _commit(positionMs);
    if (autoplay) play();
  }

  void play() {
    if (state.bookId == null || state.playing) return;
    state = state.copyWith(playing: true);
    _timer = Timer.periodic(_tick, (_) => _onTick());
  }

  void pause() {
    _stopTicker();
    state = state.copyWith(playing: false);
  }

  void toggle() => state.playing ? pause() : play();

  void seekTo(int ms) {
    final bookId = state.bookId;
    if (bookId == null) return;
    final duration = _durationOf(bookId);
    final clamped =
        duration == null ? math.max(0, ms) : ms.clamp(0, duration);
    final from = state.positionMs;
    state = state.copyWith(positionMs: clamped);
    _commit(clamped);
    if (clamped > from) _emitUnlocks(from, clamped);
  }

  void skip(bool forward) {
    final s = ref.read(settingsControllerProvider).skipSeconds;
    seekTo(state.positionMs + (forward ? s : -s) * 1000);
  }

  void nextChapter() {
    final ch = ref.read(chapterAtPositionProvider(state.bookId ?? ''));
    if (ch == null) return;
    seekTo(ch.endMs + 1);
  }

  void previousChapter() {
    final bookId = state.bookId;
    if (bookId == null) return;
    final ch = ref.read(chapterAtPositionProvider(bookId));
    if (ch == null) return;
    final chapters =
        ref.read(chaptersOfProvider(bookId)).value ?? const [];
    // Within the first 5 s of a chapter, go to the previous one.
    final target =
        state.positionMs - ch.startMs < 5000 && ch.idx > 0 && ch.idx <= chapters.length - 1
            ? chapters[ch.idx - 1].startMs
            : ch.startMs;
    seekTo(target);
  }

  void cycleSpeed() {
    const steps = PlayerState.speedSteps;
    final i = steps.indexOf(state.speed);
    state = state.copyWith(speed: steps[(i + 1) % steps.length]);
  }

  void setVolume(double v) =>
      state = state.copyWith(volume: v.clamp(0.0, 1.0));

  void toggleTranscript() =>
      state = state.copyWith(transcriptVisible: !state.transcriptVisible);

  // --- Sleep timer -----------------------------------------------------------

  void setSleepMinutes(int minutes) => state =
      state.copyWith(sleepTimer: SleepTimer.minutes(remainingMs: minutes * 60000));

  void setSleepEndOfChapter() =>
      state = state.copyWith(sleepTimer: const SleepTimer.endOfChapter());

  void cancelSleepTimer() =>
      state = state.copyWith(sleepTimer: const SleepTimer.off());

  // --- Ticker ----------------------------------------------------------------

  void _onTick() {
    final bookId = state.bookId;
    if (bookId == null) return;
    final from = state.positionMs;
    final advance = (_tick.inMilliseconds * state.speed).round();
    var to = from + advance;

    final duration = _durationOf(bookId);
    var finished = false;
    if (duration != null && to >= duration) {
      to = duration;
      finished = true;
    }

    // Sleep timer bookkeeping (counts wall time, not audio time).
    var sleep = state.sleepTimer;
    var sleepExpired = false;
    switch (sleep) {
      case SleepTimerMinutes(:final remainingMs):
        final left = remainingMs - _tick.inMilliseconds;
        if (left <= 0) {
          sleepExpired = true;
          sleep = const SleepTimer.off();
        } else {
          sleep = SleepTimer.minutes(remainingMs: left);
        }
      case SleepTimerEndOfChapter():
        final ch = ref.read(chapterAtPositionProvider(bookId));
        if (ch != null && to >= ch.endMs) {
          to = ch.endMs - 1;
          sleepExpired = true;
          sleep = const SleepTimer.off();
        }
      case SleepTimerOff():
        break;
    }

    state = state.copyWith(positionMs: to, sleepTimer: sleep);
    _commit(to);
    _emitUnlocks(from, to);

    if (finished || sleepExpired) pause();
  }

  void _commit(int positionMs) {
    final bookId = state.bookId;
    if (bookId == null) return;
    ref.read(progressControllerProvider.notifier).update(bookId, positionMs);
  }

  void _emitUnlocks(int fromMs, int toMs) {
    final bookId = state.bookId;
    if (bookId == null) return;
    final events = ref
        .read(companionRepositoryProvider)
        .unlockEventsBetween(bookId, fromMs, toMs);
    final toasts = ref.read(toastControllerProvider.notifier);
    for (final e in events) {
      toasts.show(e);
    }
  }

  void _stopTicker() {
    _timer?.cancel();
    _timer = null;
  }
}
