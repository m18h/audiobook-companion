import 'dart:async';
import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../app/toast.dart';
import '../../../core/abs/abs_api.dart';
import '../../../core/abs/token_controller.dart';
import '../../../core/utils/mock_flags.dart';
import '../../entities/application/companion_providers.dart';
import '../../library/application/library_providers.dart';
import '../../library/data/mock_library.dart';
import '../../settings/application/settings_controller.dart';
import '../domain/playback_engine.dart';
import '../domain/player_state.dart';
import 'play_sync.dart';
import 'playback_providers.dart';
import 'progress_controller.dart';

part 'player_controller.g.dart';

/// What is playing and where. Owns the rules around the engine: sleep timer,
/// recording what was heard, unlocks, and recovering a lost stream.
@Riverpod(keepAlive: true)
class PlayerController extends _$PlayerController {
  /// Waits before reloading a stream that broke; after the last, give up.
  static const _recoverAfter = [
    Duration.zero,
    Duration(seconds: 2),
    Duration(seconds: 6),
  ];

  /// A larger step between two engine ticks is a jump, not listening.
  static const _maxTickMs = 10 * 1000;

  late PlaybackEngine _engine;
  late PlaySync _sync;

  /// The book in the engine.
  String? _loaded;

  /// Bumped by every play/pause/book change: async work started before the
  /// latest one must not finish.
  int _request = 0;
  bool _starting = false;

  /// Seeks still under way; a reload drops them (they may never finish).
  Object? _seeking;
  int _recoveries = 0;
  Timer? _recover;

  /// Position up to which listening was recorded.
  int _recordedMs = 0;
  String? _shownChapter;

  /// Keeps chapters and characters loaded for [_unlock] with no screen open.
  final _held = <ProviderSubscription<Object?>>[];
  String? _heldBook;

  @override
  PlayerState build() {
    _engine = ref.read(playbackEngineProvider);
    _sync = ref.read(playSyncProvider.notifier);
    final subs = [
      _engine.positions.listen(_onPosition),
      _engine.states.listen(_onEngineState),
      _engine.errors.listen((_) => _onStreamLost()),
      _engine.commands.listen((c) => switch (c) {
            RemoteCommand.play => play(),
            RemoteCommand.pause => pause(),
            RemoteCommand.back => skip(false),
            RemoteCommand.forward => skip(true),
          }),
    ];
    ref.onDispose(() {
      _recover?.cancel();
      for (final s in subs) {
        s.cancel();
      }
    });
    ref.listen(progressControllerProvider, (_, _) => _adoptPosition());
    ref.listen(settingsControllerProvider.select((s) => s.connected),
        (_, connected) {
      if (!connected && !mockSignedIn) _eject();
    });
    // Just signed in: offer the book they were last in.
    ref.listen(settingsControllerProvider.select((s) => s.lastBookId),
        (_, id) {
      if (id != null && state.bookId == null) loadBook(id);
    });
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
    if (bookId != state.bookId) {
      pause();
      _sync.closeSitting();
      _shownChapter = null;
      state = state.copyWith(
        bookId: bookId,
        positionMs:
            ref.read(progressControllerProvider.notifier).of(bookId).currentMs,
      );
      ref.read(settingsControllerProvider.notifier).setLastBookId(bookId);
    }
    if (positionMs != null) seekTo(positionMs);
    if (autoplay) unawaited(play(fromHere: positionMs != null));
  }

  /// [fromHere]: the listener chose this spot, so don't look for a newer one
  /// on the server.
  Future<void> play({bool fromHere = false}) async {
    final bookId = state.bookId;
    if (bookId == null || state.playing) return;
    _recoveries = 0;
    await _start(bookId, catchUp: !fromHere);
  }

  Future<void> _start(String bookId, {bool catchUp = false}) async {
    final request = ++_request;
    state = state.copyWith(playing: true, loading: true);
    _starting = true;
    _hold(bookId);
    try {
      if (catchUp) {
        await _sync.catchUp(bookId);
        if (request != _request) return;
        final p = ref.read(bookProgressProvider(bookId)).currentMs;
        if (p != state.positionMs) {
          state = state.copyWith(positionMs: p);
          if (_loaded == bookId) await _engine.seek(p);
        }
      }
      final duration = _durationOf(bookId);
      if (duration != null && state.positionMs >= duration - 1000) {
        // Playing a finished book starts it over; what it unlocked stays.
        state = state.copyWith(positionMs: 0);
        if (_loaded == bookId) await _engine.seek(0);
      }
      if (_loaded != bookId) {
        final tracks = await _tracksOf(bookId);
        if (request != _request) return;
        _loaded = null;
        _seeking = null;
        await _engine.load(tracks, state.positionMs);
        if (request != _request) return;
        _loaded = bookId;
        await _engine.setSpeed(state.speed);
        await _engine.setVolume(state.volume);
      }
      if (request != _request) return;
      _sync.playing = bookId;
      _recordedMs = state.positionMs;
      _shownChapter = null;
      _showNowPlaying();
      await _engine.play();
    } on AbsApiException catch (e) {
      if (request != _request) return;
      _starting = false;
      // Mid-listening the connection may well come back in a moment.
      if (_recoveries > 0 && e.kind == AbsFailureKind.network) {
        _onStreamLost();
      } else {
        _giveUp(e.kind);
      }
    } catch (_) {
      // The engine couldn't open the audio.
      if (request == _request) {
        _starting = false;
        _onStreamLost();
      }
    } finally {
      if (request == _request) _starting = false;
    }
  }

  Future<List<EngineTrack>> _tracksOf(String bookId) async {
    if (!mockSignedIn) {
      return ref.read(mediaRepositoryProvider).tracksOf(bookId);
    }
    return [
      EngineTrack(uri: Uri(), durationMs: _durationOf(bookId) ?? 1 << 40),
    ];
  }

  void pause() {
    if (_paused()) unawaited(_engine.pause());
  }

  /// Everything about pausing except telling the engine.
  bool _paused() {
    _request++;
    _starting = false;
    _recover?.cancel();
    if (state.bookId == null || !state.playing) return false;
    state = state.copyWith(playing: false, loading: false);
    _sync.playing = null;
    _record(state.positionMs, heard: true, now: true);
    return true;
  }

  void toggle() => state.playing ? pause() : unawaited(play());

  void seekTo(int ms) {
    final bookId = state.bookId;
    if (bookId == null) return;
    final duration = _durationOf(bookId);
    final target = duration == null ? math.max(0, ms) : ms.clamp(0, duration);
    if (state.playing) _record(state.positionMs, heard: true);
    state = state.copyWith(positionMs: target);
    _record(target, heard: false, now: true);
    if (_loaded == bookId) unawaited(_seekEngine(target));
  }

  Future<void> _seekEngine(int ms) async {
    // Ticks until the latest one lands still carry the old position.
    final seek = _seeking = Object();
    try {
      await _engine.seek(ms);
    } catch (_) {
      // The stream broke meanwhile; the engine reports that itself.
    } finally {
      if (_seeking == seek) _seeking = null;
    }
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
    // What was heard so far counts at the old speed.
    if (state.playing) _record(state.positionMs, heard: true);
    state = state.copyWith(speed: steps[(i + 1) % steps.length]);
    unawaited(_engine.setSpeed(state.speed));
  }

  void setVolume(double v) {
    state = state.copyWith(volume: v.clamp(0.0, 1.0));
    unawaited(_engine.setVolume(state.volume));
  }

  void toggleTranscript() =>
      state = state.copyWith(transcriptVisible: !state.transcriptVisible);

  // --- Sleep timer -----------------------------------------------------------

  void setSleepMinutes(int minutes) => state =
      state.copyWith(sleepTimer: SleepTimer.minutes(remainingMs: minutes * 60000));

  void setSleepEndOfChapter() =>
      state = state.copyWith(sleepTimer: const SleepTimer.endOfChapter());

  void cancelSleepTimer() =>
      state = state.copyWith(sleepTimer: const SleepTimer.off());

  // --- Engine events ---------------------------------------------------------

  void _onPosition(int at) {
    final bookId = state.bookId;
    if (bookId == null ||
        !state.playing ||
        _starting ||
        _seeking != null ||
        _loaded != bookId) {
      return;
    }
    final from = state.positionMs;
    if (at == from) return;
    var to = at;
    final heardMs = to > from && to - from <= _maxTickMs
        ? ((to - from) / state.speed).round()
        : 0;
    if (heardMs > 0) _recoveries = 0;

    // The sleep timer counts listening time, so buffering doesn't use it up.
    var sleep = state.sleepTimer;
    var asleep = false;
    switch (sleep) {
      case SleepTimerMinutes(:final remainingMs):
        asleep = remainingMs <= heardMs;
        sleep = asleep
            ? const SleepTimer.off()
            : SleepTimer.minutes(remainingMs: remainingMs - heardMs);
      case SleepTimerEndOfChapter():
        final ch = ref.read(chapterAtPositionProvider(bookId));
        if (ch != null && from < ch.endMs && to >= ch.endMs) {
          to = ch.endMs - 1;
          asleep = true;
          sleep = const SleepTimer.off();
        }
      case SleepTimerOff():
        break;
    }

    state = state.copyWith(positionMs: to, loading: false, sleepTimer: sleep);
    // Once a second is plenty for everything derived from progress.
    if (to < _recordedMs || to - _recordedMs >= 1000) {
      _record(to, heard: heardMs > 0);
    }
    if (asleep) {
      pause();
      if (to != at) unawaited(_seekEngine(to));
    }
  }

  void _onEngineState(({bool playing, EnginePhase phase}) s) {
    if (_starting || _loaded == null || _loaded != state.bookId) return;
    if (s.phase == EnginePhase.completed) {
      if (!state.playing) return;
      final end = _durationOf(_loaded!) ?? state.positionMs;
      state = state.copyWith(positionMs: end);
      pause();
      return;
    }
    if (s.phase == EnginePhase.idle) return; // an error follows
    if (state.playing && !s.playing) {
      // A phone call, unplugged headphones. Pausing the engine again would
      // make it forget to resume after the call.
      _paused();
    } else if (!state.playing && s.playing) {
      unawaited(play(fromHere: true)); // the call ended
    } else if (state.playing) {
      state = state.copyWith(loading: s.phase == EnginePhase.loading);
    }
  }

  /// Usually the stream's token ran out (they last an hour) or the
  /// connection dropped: load again from the same place.
  void _onStreamLost() {
    final bookId = state.bookId;
    if (bookId == null ||
        !state.playing ||
        _starting ||
        (_recover?.isActive ?? false)) {
      return;
    }
    _loaded = null;
    if (_recoveries >= _recoverAfter.length) {
      _giveUp(AbsFailureKind.network);
      return;
    }
    state = state.copyWith(loading: true);
    final request = _request;
    // Loading asks the server for the book's files, which renews the token.
    _recover = Timer(_recoverAfter[_recoveries++], () {
      if (request == _request && ref.mounted) unawaited(_start(bookId));
    });
  }

  void _giveUp(AbsFailureKind kind) {
    pause();
    ref.read(toastControllerProvider.notifier).show(switch (kind) {
          AbsFailureKind.notFound => 'This book is no longer on the server.',
          AbsFailureKind.invalid => 'This book has no audio to play.',
          _ => 'Can’t reach your server. Download books to play them offline.',
        });
  }

  // --- Progress --------------------------------------------------------------

  /// Progress changed elsewhere (another device, "mark as finished") while
  /// this book is paused: follow it.
  void _adoptPosition() {
    final bookId = state.bookId;
    if (bookId == null || state.playing) return;
    final p = ref.read(progressControllerProvider.notifier).of(bookId);
    if (p.currentMs == state.positionMs) return;
    state = state.copyWith(positionMs: p.currentMs);
    if (_loaded == bookId) unawaited(_seekEngine(p.currentMs));
  }

  /// Save the position. [heard]: the stretch since the last call was
  /// listened to rather than jumped over.
  void _record(int positionMs, {required bool heard, bool now = false}) {
    final bookId = state.bookId!;
    final from = heard ? _recordedMs : positionMs;
    _recordedMs = positionMs;
    final progress = ref.read(progressControllerProvider.notifier);
    final furthest = progress.of(bookId).furthestMs;
    progress.update(bookId, positionMs);
    _sync.record(
      bookId,
      fromMs: from,
      positionMs: positionMs,
      listenedMs: heard
          ? (math.max(0, positionMs - from) / state.speed).round()
          : 0,
      now: now,
    );
    if (positionMs > furthest) _unlock(bookId, furthest, positionMs);
  }

  /// Tell what crossing from [fromMs] to [toMs] for the first time opened.
  void _unlock(String bookId, int fromMs, int toMs) {
    if (!ref.read(settingsControllerProvider).spoilerProtection) return;
    final toasts = ref.read(toastControllerProvider.notifier);
    final events = mockSignedIn
        ? ref
            .read(companionRepositoryProvider)
            .unlockEventsBetween(bookId, fromMs, toMs)
        : ref.read(unlocksBetweenProvider(bookId, fromMs, toMs));
    // A jump can open dozens; one line then.
    if (events.length > 3) {
      toasts.show('${events.length} things unlocked');
    } else {
      events.forEach(toasts.show);
    }
  }

  void _hold(String? bookId) {
    if (_heldBook == bookId) return;
    _heldBook = bookId;
    for (final s in _held) {
      s.close();
    }
    _held.clear();
    if (bookId == null) return;
    _held.addAll([
      ref.listen(chaptersOfProvider(bookId), (_, _) {}),
      ref.listen(bookByIdProvider(bookId), (_, _) => _showNowPlaying()),
      ref.listen(
          chapterAtPositionProvider(bookId), (_, _) => _showNowPlaying()),
      if (!mockSignedIn) ref.listen(dbEntitiesProvider(bookId), (_, _) {}),
    ]);
  }

  /// Update the lock screen when the chapter changed.
  void _showNowPlaying() {
    final bookId = state.bookId;
    if (bookId == null || _loaded != bookId) return;
    final book = ref.read(bookByIdProvider(bookId)).value;
    if (book == null) return;
    final chapter = ref.read(chapterAtPositionProvider(bookId));
    final key = '$bookId/${chapter?.idx}/${chapter?.title}';
    if (key == _shownChapter) return;
    _shownChapter = key;
    final access = ref.read(tokenControllerProvider)?.access;
    _engine.show(NowPlaying(
      bookId: bookId,
      title: chapter?.title ?? book.title,
      book: book.title,
      author: book.author,
      durationMs: book.durationMs,
      coverUrl: book.coverUrl,
      coverHeaders:
          access == null ? null : {'Authorization': 'Bearer $access'},
    ));
  }

  /// Signed out: the audio and position belong to that account.
  void _eject() {
    pause();
    _sync.closeSitting();
    _loaded = null;
    _hold(null);
    unawaited(_engine.stop());
    state = PlayerState(speed: state.speed, volume: state.volume);
  }
}
