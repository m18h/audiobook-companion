import 'dart:async';

import 'package:audiobook_companion/app/toast.dart';
import 'package:audiobook_companion/core/db/app_database.dart';
import 'package:audiobook_companion/features/player/application/play_sync.dart';
import 'package:audiobook_companion/features/player/application/playback_providers.dart';
import 'package:audiobook_companion/features/player/application/player_controller.dart';
import 'package:audiobook_companion/features/player/application/progress_controller.dart';
import 'package:audiobook_companion/features/player/domain/playback_engine.dart';
import 'package:audiobook_companion/features/player/domain/player_state.dart';
import 'package:audiobook_companion/features/settings/application/settings_controller.dart';
import 'package:audiobook_companion/features/settings/domain/app_settings.dart';
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart' hide EnginePhase;

import 'support/fake_abs.dart';

class _Engine implements PlaybackEngine {
  final _positions = StreamController<int>.broadcast(sync: true);
  final _states = StreamController<({bool playing, EnginePhase phase})>
      .broadcast(sync: true);
  final _errors = StreamController<Object>.broadcast(sync: true);
  final _commands = StreamController<RemoteCommand>.broadcast(sync: true);
  final loads = <(List<EngineTrack>, int)>[];
  int pauses = 0;
  bool playing = false;
  int? sought;
  bool stuck = false;
  NowPlaying? shown;

  void tick(int ms) => _positions.add(ms);
  void emit({required bool playing, EnginePhase phase = EnginePhase.ready}) {
    this.playing = playing;
    _states.add((playing: playing, phase: phase));
  }

  void fail() => _errors.add('source error');
  void press(RemoteCommand c) => _commands.add(c);

  @override
  Stream<int> get positions => _positions.stream;
  @override
  Stream<({bool playing, EnginePhase phase})> get states => _states.stream;
  @override
  Stream<Object> get errors => _errors.stream;
  @override
  Stream<RemoteCommand> get commands => _commands.stream;
  @override
  Future<void> load(List<EngineTrack> t, int ms) async => loads.add((t, ms));
  @override
  Future<void> play() async {
    playing = true;
    scheduleMicrotask(() => emit(playing: playing));
  }
  @override
  Future<void> pause() async {
    pauses++;
    playing = false;
    scheduleMicrotask(() => emit(playing: playing));
  }

  @override
  Future<void> seek(int ms) {
    sought = ms;
    return stuck ? Completer<void>().future : Future.value();
  }
  @override
  Future<void> stop() async {
    playing = false;
    shown = null;
  }

  @override
  Future<void> setSpeed(double speed) async {}
  @override
  Future<void> setVolume(double volume) async {}
  @override
  void show(NowPlaying item) => shown = item;
}

void main() {
  late FakeAbs abs;
  late AppDatabase db;
  late _Engine engine;

  Future<ProviderContainer> open(
      {AppSettings settings = const AppSettings(lastBookId: 'b1')}) async {
    final c = await signedIn(abs, db: db, settings: settings, overrides: [
      playbackEngineProvider.overrideWithValue(engine),
    ]);
    c.listen(playerControllerProvider, (_, _) {}); // as the app root does
    return c;
  }

  setUp(() async {
    abs = await FakeAbs.start();
    db = AppDatabase(NativeDatabase.memory());
    engine = _Engine();
    await db.replaceLibraryBooks([
      for (final id in ['b1', 'b2'])
        LibraryBooksCompanion.insert(
          bookId: id,
          title: 'Book $id',
          author: 'A',
          durationMs: FakeAbs.durationMs,
          updatedAt: 1,
        ),
    ]);
  });
  tearDown(() => db.close());

  PlayerState stateOf(ProviderContainer c) => c.read(playerControllerProvider);
  PlayerController player(ProviderContainer c) =>
      c.read(playerControllerProvider.notifier);
  int current(ProviderContainer c) =>
      c.read(progressControllerProvider.notifier).of('b1').currentMs;
  Future<Map<String, dynamic>> synced(ProviderContainer c) async {
    await c.read(playSyncProvider.notifier).sync();
    return abs.sessions.values.single;
  }

  /// Playing b1 from [ms] with chapters loaded.
  Future<ProviderContainer> playing({int ms = 0}) async {
    final c = await open();
    if (ms > 0) player(c).seekTo(ms);
    unawaited(player(c).play(fromHere: true));
    // Chapters arrive a moment after the sound.
    await until(() =>
        engine.playing && ['One', 'Two'].contains(engine.shown?.title));
    return c;
  }

  test('streams both files with the token, from the saved place', () async {
    final c = await playing(ms: 60000);
    final (tracks, at) = engine.loads.single;
    expect(at, 60000);
    expect(tracks.map((t) => '${t.uri}'), [
      '${abs.url}/api/items/b1/file/10',
      '${abs.url}/api/items/b1/file/11',
    ]);
    expect(tracks.first.headers, {'Authorization': 'Bearer at'});
    expect(locateInTracks(tracks, 60000), (1, 10000));
    expect(engine.shown!.title, 'Two');
    expect(stateOf(c).playing, isTrue);
  });

  test('counts listening, not jumps, and at the speed it was heard', () async {
    final c = await playing();
    engine.tick(1000);
    engine.tick(2000);
    player(c).cycleSpeed(); // 1.25×
    engine.tick(4500);
    player(c).seekTo(60000);
    engine.tick(5000); // the old position, from before the seek landed
    await Future<void>.delayed(Duration.zero);
    engine.tick(61250);
    player(c).pause();
    expect(current(c), 61250);
    final s = await synced(c);
    expect(s['currentTime'], 61.25);
    expect(s['timeListening'], 2.0 + 2.0 + 1.0);
  });

  test('a phone call pauses, and playback resumes after it', () async {
    final c = await playing();
    engine.emit(playing: false);
    expect(stateOf(c).playing, isFalse);
    // Pausing it ourselves would cancel the engine's own resume.
    expect(engine.pauses, 0);
    engine.emit(playing: true);
    await until(() => stateOf(c).playing);
    expect(engine.loads, hasLength(1));
  });

  test('a lost stream reloads at the same place', () async {
    final c = await playing();
    engine.tick(3000);
    engine.fail();
    await until(() => engine.loads.length == 2);
    expect(engine.loads.last.$2, 3000);
    expect(stateOf(c).playing, isTrue);
  });

  test('a jump that breaks the stream is followed after the reload', () async {
    final c = await playing();
    engine.stuck = true; // the token ran out: the jump never lands
    player(c).seekTo(60000);
    engine.fail();
    await until(() => engine.loads.length == 2);
    expect(engine.loads.last.$2, 60000);
    await until(() => engine.playing);
    await Future<void>.delayed(const Duration(milliseconds: 20));
    engine.tick(62000);
    expect(stateOf(c).positionMs, 62000);
    expect(stateOf(c).loading, isFalse);
  });

  test('offline without a download: stops and says why', () async {
    final c = await open();
    abs.online = false;
    await player(c).play();
    expect(stateOf(c).playing, isFalse);
    expect(engine.loads, isEmpty);
    expect(c.read(toastControllerProvider), contains('Download'));
  });

  test('lock screen: a double press skips seconds, never a chapter', () async {
    final c = await playing();
    engine.press(RemoteCommand.forward);
    expect(stateOf(c).positionMs,
        c.read(settingsControllerProvider).skipSeconds * 1000);
    engine.press(RemoteCommand.pause);
    expect(stateOf(c).playing, isFalse);
  });

  test('sleep at end of chapter stops inside the chapter', () async {
    final c = await playing(ms: 48000);
    player(c).setSleepEndOfChapter();
    engine.tick(49000);
    expect(stateOf(c).playing, isTrue);
    engine.tick(50400);
    expect(stateOf(c).playing, isFalse);
    expect(stateOf(c).positionMs, 49999);
    expect(engine.sought, 49999);
    expect(c.read(progressControllerProvider)['b1']!.furthestMs, 49999);
  });

  test('the sleep timer runs on listening time', () async {
    final c = await playing();
    player(c).setSleepMinutes(1);
    for (var ms = 1000; ms <= 59000; ms += 1000) {
      engine.tick(ms);
    }
    expect(stateOf(c).playing, isTrue);
    engine.tick(60000);
    expect(stateOf(c).playing, isFalse);
  });

  test('reaching the end finishes the book; play starts it over', () async {
    final c = await playing(ms: 98000);
    engine.emit(playing: true, phase: EnginePhase.completed);
    expect(stateOf(c).playing, isFalse);
    expect(current(c), FakeAbs.durationMs);
    await player(c).play(fromHere: true);
    expect(engine.sought, 0);
    expect(stateOf(c).positionMs, 0);
    expect(c.read(progressControllerProvider)['b1']!.furthestMs,
        FakeAbs.durationMs);
  });

  test('a paused book follows another device', () async {
    final c = await open();
    abs.listenElsewhere('b1', 42);
    await c.read(playSyncProvider.notifier).sync();
    expect(stateOf(c).positionMs, 42000);
  });

  test('unlocks are announced once, only for new ground', () async {
    await db.into(db.entityRows).insert(EntityRowsCompanion.insert(
          id: 'e1',
          bookId: 'b1',
          kind: 'character',
          name: 'Ada',
          firstHeardMs: 2500,
          firstChapterIdx: 0,
          updatedAt: 1,
        ));
    final c = await playing();
    final shown = <String?>[];
    c.listen(toastControllerProvider, (_, t) => shown.add(t));
    await Future<void>.delayed(const Duration(milliseconds: 100));
    engine.tick(2000);
    expect(shown, isEmpty);
    engine.tick(3000);
    expect(shown, ['New character: Ada']);
    player(c).seekTo(0);
    await Future<void>.delayed(Duration.zero);
    engine.tick(1000);
    engine.tick(3000);
    expect(shown, hasLength(1));
  });

  test('signing out stops playback and clears the player', () async {
    final c = await playing();
    engine.tick(4000);
    c.read(settingsControllerProvider.notifier).signOut();
    await until(() => stateOf(c).bookId == null);
    expect(engine.playing, isFalse);
    await until(() => abs.sessions.isEmpty);
    expect((await db.unsyncedSessions('u1')).single.currentMs, 4000);
  });
}
