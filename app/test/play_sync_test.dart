import 'dart:async';

import 'package:audiobook_companion/core/db/app_database.dart';
import 'package:audiobook_companion/features/player/application/play_sync.dart';
import 'package:audiobook_companion/features/player/application/playback_providers.dart';
import 'package:audiobook_companion/features/player/application/progress_controller.dart';
import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/fake_abs.dart';

void main() {
  late FakeAbs abs;
  late AppDatabase db;

  setUp(() async {
    abs = await FakeAbs.start();
    db = AppDatabase(NativeDatabase.memory());
  });
  tearDown(() => db.close());

  PlaySync syncOf(ProviderContainer c) => c.read(playSyncProvider.notifier);
  ProgressController progressOf(ProviderContainer c) =>
      c.read(progressControllerProvider.notifier);

  /// What the player does for a stretch of listening.
  void listen(ProviderContainer c, String book, int fromMs, int toMs) {
    progressOf(c).update(book, toMs);
    syncOf(c).record(book,
        fromMs: fromMs, positionMs: toMs, listenedMs: toMs - fromMs, now: true);
  }

  ListeningSessionsCompanion session(String id, int ms, int at) =>
      ListeningSessionsCompanion.insert(
        id: id,
        userId: 'u1',
        bookId: 'b1',
        startMs: 0,
        currentMs: ms,
        listenedMs: 1000,
        startedAt: at,
        updatedAt: at,
      );

  test('listening offline reaches ABS once it is back', () async {
    final network = StreamController<NetworkKind>();
    addTearDown(network.close);
    final c = await signedIn(abs, db: db, network: network.stream);
    c.listen(playSyncProvider, (_, _) {}); // as the app root does
    abs.online = false;
    network.add(NetworkKind.none);
    listen(c, 'b1', 1000, 31000);
    await syncOf(c).sync();
    expect(abs.sessions, isEmpty);
    expect(await db.unsyncedSessions('u1'), hasLength(1));

    abs.online = true;
    network.add(NetworkKind.unmetered);
    await until(() => abs.sessions.isNotEmpty);
    final s = abs.sessions.values.single;
    expect((s['startTime'], s['currentTime'], s['timeListening']),
        (1.0, 31.0, 30.0));
    expect(abs.progress['b1']!['currentTime'], 31.0);
    await syncOf(c).sync();
    expect(await db.unsyncedSessions('u1'), isEmpty);
  });

  test('several offline sittings in a book new to ABS keep the latest place',
      () async {
    final c = await signedIn(abs, db: db);
    final now = AppDatabase.now();
    await db.upsertListeningSession(session('old', 10000, now - 7200000));
    await db.upsertListeningSession(session('new', 60000, now - 3600000));
    progressOf(c).update('b1', 60000);
    expect(await syncOf(c).sync(), isNull);
    expect(abs.sessions.keys, containsAll(['old', 'new']));
    expect(abs.progress['b1']!['currentTime'], 60.0);
    expect(progressOf(c).of('b1').currentMs, 60000);
  });

  test('whichever device listened last decides the place', () async {
    final c = await signedIn(abs, db: db);
    abs.listenElsewhere('b1', 20, at: AppDatabase.now() - 60000);
    listen(c, 'b1', 70000, 80000);
    await syncOf(c).sync();
    expect(abs.progress['b1']!['currentTime'], 80.0);
    expect(progressOf(c).of('b1').currentMs, 80000);

    abs.listenElsewhere('b1', 40, at: AppDatabase.now() + 1000);
    await syncOf(c).sync();
    expect(progressOf(c).of('b1').currentMs, 40000);
    // Going back never re-seals.
    expect(progressOf(c).of('b1').furthestMs, 80000);
  });

  test('the book playing here is not moved by another device', () async {
    final c = await signedIn(abs, db: db);
    progressOf(c).update('b1', 5000);
    syncOf(c).playing = 'b1';
    abs.listenElsewhere('b1', 90, at: AppDatabase.now() + 1000);
    await syncOf(c).sync();
    expect(progressOf(c).of('b1').currentMs, 5000);
  });

  test('one sitting is one session, updated as it goes', () async {
    final c = await signedIn(abs, db: db);
    listen(c, 'b1', 0, 10000);
    await syncOf(c).sync();
    listen(c, 'b1', 10000, 25000);
    await syncOf(c).sync();
    expect(abs.sessions.values.single['timeListening'], 25.0);
    listen(c, 'b2', 0, 1000);
    await syncOf(c).sync();
    expect(abs.sessions, hasLength(2));
  });

  test('a deleted book does not hold up the rest', () async {
    final c = await signedIn(abs, db: db);
    listen(c, 'gone', 0, 1000);
    await syncOf(c).mark('gone', finished: true, durationMs: 1000);
    listen(c, 'b1', 0, 5000);
    expect(await syncOf(c).sync(), isNull);
    expect(abs.progress['b1']!['currentTime'], 5.0);
    expect(await db.unsyncedSessions('u1'), isEmpty);
    expect(await db.progressMarksOf('u1'), isEmpty);
  });

  test('listening of one account is never sent for another', () async {
    final a = await signedIn(abs, db: db);
    abs.online = false;
    listen(a, 'b1', 0, 5000);
    await syncOf(a).sync();
    abs.online = true;
    final b = await signedIn(abs, db: db, userId: 'u2');
    await syncOf(b).sync();
    expect(abs.sessions, isEmpty);
    expect(await db.unsyncedSessions('u1'), hasLength(1));
  });

  test('a wrong phone clock does not lose listening', () async {
    final c = await signedIn(abs, db: db);
    final hourAgo = AppDatabase.now() - 3600000;
    abs.listenElsewhere('b1', 20, at: hourAgo);
    await db.upsertListeningSession(
        session('s', 60000, AppDatabase.now()).copyWith(
            syncedAt: const Value(0)));
    await syncOf(c).sync();
    expect(abs.progress['b1']!['currentTime'], 60.0);
  });

  group('finished and unread', () {
    test('unread offline survives the server saying otherwise', () async {
      final c = await signedIn(abs, db: db);
      abs.listenElsewhere('b1', 80, at: AppDatabase.now() - 1000);
      await syncOf(c).sync();
      expect(progressOf(c).of('b1').furthestMs, 80000);

      abs.online = false;
      await syncOf(c).mark('b1', finished: false, durationMs: 100000);
      await syncOf(c).sync();
      abs.online = true;
      await syncOf(c).sync();
      expect(abs.progress['b1']!['currentTime'], 0);
      expect(progressOf(c).of('b1').furthestMs, 0);
      await syncOf(c).sync();
      expect(progressOf(c).of('b1').furthestMs, 0);
      expect(await db.progressMarksOf('u1'), isEmpty);
    });

    test('listening after a mark wins, also on a book new to ABS', () async {
      final c = await signedIn(abs, db: db);
      abs.online = false;
      await syncOf(c).mark('b1', finished: true, durationMs: 100000);
      await Future<void>.delayed(const Duration(milliseconds: 5));
      listen(c, 'b1', 0, 7000);
      await syncOf(c).sync();
      abs.online = true;
      await syncOf(c).sync();
      expect(abs.progress['b1'],
          containsPair('currentTime', 7.0));
      expect(abs.progress['b1'], containsPair('isFinished', false));
    });

    test('newer listening elsewhere beats an older mark', () async {
      final c = await signedIn(abs, db: db);
      abs.online = false;
      await syncOf(c).mark('b1', finished: true, durationMs: 100000);
      abs.listenElsewhere('b1', 30, at: AppDatabase.now() + 5000);
      abs.online = true;
      await syncOf(c).sync();
      expect(abs.progress['b1']!['currentTime'], 30);
      expect(progressOf(c).of('b1').currentMs, 30000);
    });

    test('finished on ABS is finished here', () async {
      final c = await signedIn(abs, db: db);
      abs.listenElsewhere('b1', 12);
      abs.progress['b1']!['isFinished'] = true;
      await syncOf(c).sync();
      expect(progressOf(c).of('b1').currentMs, FakeAbs.durationMs);
    });
  });
}
