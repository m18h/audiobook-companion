import 'dart:async';
import 'dart:io';

import 'package:audiobook_companion/core/abs/abs_api.dart';
import 'package:audiobook_companion/core/abs/abs_http.dart';
import 'package:audiobook_companion/core/db/app_database.dart';
import 'package:audiobook_companion/core/db/db_provider.dart';
import 'package:audiobook_companion/features/library/application/library_providers.dart';
import 'package:audiobook_companion/features/player/application/download_controller.dart';
import 'package:audiobook_companion/features/player/application/playback_providers.dart';
import 'package:audiobook_companion/features/player/data/media_repository.dart';
import 'package:audiobook_companion/features/settings/domain/app_settings.dart';
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/fake_abs.dart';

void main() {
  late FakeAbs abs;
  late AppDatabase db;
  late Directory docs;

  setUp(() async {
    abs = await FakeAbs.start();
    db = AppDatabase(NativeDatabase.memory());
    docs = Directory.systemTemp.createTempSync('companion_dl');
  });
  tearDown(() async {
    await db.close();
    docs.deleteSync(recursive: true);
  });

  Future<ProviderContainer> open({Stream<NetworkKind>? network}) async {
    final c = await signedIn(abs,
        db: db,
        network: network,
        settings: const AppSettings(downloadOnWifiOnly: true),
        overrides: [
      mediaRepositoryProvider.overrideWith((ref) => MediaRepository(
            ref.watch(appDatabaseProvider),
            ref.watch(absApiProvider),
            baseUrl: abs.url,
            accessToken: () => 'at',
            documents: () async => docs,
          )),
    ]);
    c.listen(downloadControllerProvider, (_, _) {}); // as the app root does
    return c;
  }

  Future<String?> stateOf(String book) async =>
      (await db.bookMediaOf(book))?.download;
  Future<void> untilState(String book, String state) async {
    for (var i = 0; i < 250 && await stateOf(book) != state; i++) {
      await Future<void>.delayed(const Duration(milliseconds: 20));
    }
    expect(await stateOf(book), state);
  }

  test('a downloaded book plays and shows chapters without a server',
      () async {
    final c = await open();
    await c.read(downloadControllerProvider.notifier).start('b1');
    await untilState('b1', kDownloadDone);
    abs.online = false;

    final tracks = await c.read(mediaRepositoryProvider).tracksOf('b1');
    expect([for (final t in tracks) t.uri.scheme], ['file', 'file']);
    expect(tracks.first.uri.path, endsWith('/10.mp3'));
    expect(tracks.first.headers, isNull);
    expect(File.fromUri(tracks[1].uri).readAsBytesSync(), abs.files['11']);
    final chapters = await c.read(chaptersOfProvider('b1').future);
    expect(chapters.map((ch) => ch.title), ['One', 'Two']);

    await c.read(downloadControllerProvider.notifier).remove('b1');
    expect(File.fromUri(tracks[0].uri).existsSync(), isFalse);
    await expectLater(c.read(mediaRepositoryProvider).tracksOf('b1'),
        throwsA(isA<AbsApiException>()));
  });

  test('a broken download continues where it stopped', () async {
    final c = await open();
    final part = File('${docs.path}/x.part');
    abs.breakAfter = 120;
    final api = c.read(absApiProvider);
    await expectLater(api.downloadResumable('b1', '10', part),
        throwsA(isA<AbsApiException>()));
    expect(part.lengthSync(), 120);
    await api.downloadResumable('b1', '10', part);
    expect(abs.ranges, [null, 'bytes=120-']);
    expect(part.readAsBytesSync(), abs.files['10']);
  });

  test('Wi-Fi only: waits on mobile data, starts on Wi-Fi', () async {
    final network = StreamController<NetworkKind>();
    addTearDown(network.close);
    final c = await open(network: network.stream);
    network.add(NetworkKind.metered);
    await Future<void>.delayed(const Duration(milliseconds: 20));
    await c.read(downloadControllerProvider.notifier).start('b1');
    await Future<void>.delayed(const Duration(milliseconds: 100));
    expect(await stateOf('b1'), kDownloadWanted);
    expect(abs.ranges, isEmpty);
    network.add(NetworkKind.unmetered);
    await untilState('b1', kDownloadDone);
  });

  test('files that vanished fall back to streaming', () async {
    final c = await open();
    await c.read(downloadControllerProvider.notifier).start('b1');
    await untilState('b1', kDownloadDone);
    Directory('${docs.path}/books').deleteSync(recursive: true);
    final tracks = await c.read(mediaRepositoryProvider).tracksOf('b1');
    expect(tracks.first.uri.scheme, 'http');
    expect(await stateOf('b1'), kDownloadNone);
  });
}
