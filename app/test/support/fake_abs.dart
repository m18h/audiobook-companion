import 'dart:convert';
import 'dart:io';

import 'package:audiobook_companion/core/abs/token_controller.dart';
import 'package:audiobook_companion/core/db/app_database.dart';
import 'package:audiobook_companion/core/db/db_provider.dart';
import 'package:audiobook_companion/core/storage/secure_store.dart';
import 'package:audiobook_companion/features/player/application/playback_providers.dart';
import 'package:audiobook_companion/features/settings/application/settings_controller.dart';
import 'package:audiobook_companion/features/settings/domain/app_settings.dart';
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _MemoryStore extends SecureStore {
  @override
  Future<void> writeTokens(
      {required String access, required String? refresh}) async {}
  @override
  Future<void> deleteTokens() async {}
}

/// Audiobookshelf 3.0's listening endpoints on a loopback port, including how
/// it settles conflicts (checked against the real server).
class FakeAbs {
  FakeAbs._(this._server) {
    _server.listen(_handle);
  }

  static Future<FakeAbs> start() async {
    // The test binding stubs HTTP with 400s; undo that once it's set up.
    TestWidgetsFlutterBinding.ensureInitialized();
    HttpOverrides.global = null;
    final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    final abs = FakeAbs._(server);
    addTearDown(() => server.close(force: true));
    return abs;
  }

  final HttpServer _server;
  String get url => 'http://127.0.0.1:${_server.port}';

  bool online = true;

  /// itemId → {currentTime, lastUpdate, isFinished, duration}.
  final progress = <String, Map<String, Object>>{};
  final sessions = <String, Map<String, dynamic>>{};
  final items = <String>{'b1', 'b2'};
  static const durationMs = 100 * 1000;

  /// Two 50 s files, two 50 s chapters.
  final files = {'10': List.filled(300, 1), '11': List.filled(200, 2)};

  /// Range headers of file requests.
  final ranges = <String?>[];

  /// Cut the next file response off after this many bytes.
  int? breakAfter;

  int get _now => DateTime.now().millisecondsSinceEpoch;

  void listenElsewhere(String item, double seconds, {int? at}) =>
      progress[item] = {
        'currentTime': seconds,
        'lastUpdate': at ?? _now,
        'isFinished': false,
        'duration': durationMs / 1000,
      };

  void _apply(String item, Map<String, Object> next, int lastUpdate) {
    // The first progress of a book gets the server's own time.
    final at = progress.containsKey(item) ? lastUpdate : _now;
    progress[item] = {
      'isFinished': false,
      'duration': durationMs / 1000,
      ...next,
      'lastUpdate': at,
    };
  }

  Map<String, Object> _json(String item) =>
      {'libraryItemId': item, ...progress[item]!};

  Future<void> _handle(HttpRequest req) async {
    final res = req.response;
    if (!online) {
      (await res.detachSocket(writeHeaders: false)).destroy();
      return;
    }
    final body = await utf8.decodeStream(req);
    Map<String, dynamic> json() => jsonDecode(body) as Map<String, dynamic>;
    final path = req.uri.pathSegments;
    Object? out;
    switch ((req.method, path)) {
      case ('POST', ['api', 'authorize']):
        out = {
          'user': {
            'id': 'u1',
            'username': 'm',
            // ABS 3 sends no token here.
            'mediaProgress': [for (final i in progress.keys) _json(i)],
          },
        };
      case ('GET', ['api', 'me', 'progress', final item]):
        out = progress.containsKey(item) ? _json(item) : null;
      case ('PATCH', ['api', 'me', 'progress', final item])
          when items.contains(item):
        final j = json();
        _apply(item, {
          'currentTime': j['currentTime'] as num,
          'isFinished': j['isFinished'] as bool,
        }, j['lastUpdate'] as int);
        out = {};
      case ('POST', ['api', 'session', 'local-all']):
        out = {
          'results': [
            for (final s
                in (json()['sessions'] as List).cast<Map<String, dynamic>>())
              _session(s),
          ],
        };
      case ('GET', ['api', 'items', final item]) when items.contains(item):
        out = {
          'id': item,
          'media': {
            'duration': durationMs / 1000,
            'metadata': {'title': item},
            'chapters': [
              {'title': 'One', 'start': 0, 'end': 50},
              {'title': 'Two', 'start': 50, 'end': 100},
            ],
            'audioFiles': [
              for (final (i, f) in files.entries.indexed)
                {
                  'ino': f.key,
                  'index': i + 1,
                  'duration': 50,
                  'metadata': {'ext': '.mp3', 'size': f.value.length},
                },
              // Left out of the book in ABS; the app must skip it too.
              {'ino': '12', 'index': 3, 'duration': 9, 'exclude': true},
            ],
          },
        };
      case ('GET', ['api', 'items', _, 'file', final ino]):
        return _file(req, files[ino]!);
    }
    res
      ..statusCode = out == null ? 404 : 200
      ..headers.contentType = ContentType.json
      ..write(jsonEncode(out ?? {}));
    await res.close();
  }

  Map<String, Object> _session(Map<String, dynamic> s) {
    final item = s['libraryItemId'] as String;
    final id = s['id'] as String;
    if (!items.contains(item)) return {'id': id, 'success': false};
    sessions[id] = s;
    final at = s['updatedAt'] as int;
    final current = progress[item]?['lastUpdate'] as int?;
    final newer = current == null || current <= at;
    if (newer) _apply(item, {'currentTime': s['currentTime'] as num}, at);
    return {'id': id, 'success': true, 'progressSynced': newer};
  }

  Future<void> _file(HttpRequest req, List<int> bytes) async {
    final range = req.headers.value('range');
    ranges.add(range);
    final from = range == null
        ? 0
        : int.parse(RegExp(r'bytes=(\d+)-').firstMatch(range)!.group(1)!);
    final res = req.response;
    if (range != null) {
      res.statusCode = 206;
      res.headers.set('content-range',
          'bytes $from-${bytes.length - 1}/${bytes.length}');
    }
    res.contentLength = bytes.length - from;
    if (breakAfter case final n?) {
      breakAfter = null;
      final socket = await res.detachSocket();
      socket.add(bytes.sublist(from, from + n));
      await socket.flush();
      socket.destroy();
      return;
    }
    res.add(bytes.sublist(from));
    await res.close();
  }
}

/// A signed-in app talking to [abs].
Future<ProviderContainer> signedIn(
  FakeAbs abs, {
  String userId = 'u1',
  AppDatabase? db,
  Stream<NetworkKind>? network,
  AppSettings settings = const AppSettings(),
  Map<String, Object>? prefs,
  List<Override> overrides = const [],
}) async {
  SharedPreferences.setMockInitialValues(prefs ?? {});
  final store = await SharedPreferences.getInstance();
  final database = db ?? AppDatabase(NativeDatabase.memory());
  final c = ProviderContainer(retry: (_, _) => null, overrides: [
    sharedPreferencesProvider.overrideWithValue(store),
    initialSettingsProvider.overrideWithValue(settings.copyWith(
      connected: true,
      serverUrl: abs.url,
      userId: userId,
    )),
    initialTokensProvider.overrideWithValue(const AuthTokens(access: 'at')),
    secureStoreProvider.overrideWithValue(_MemoryStore()),
    appDatabaseProvider.overrideWithValue(database),
    networkProvider.overrideWith(
        (ref) => network ?? Stream.value(NetworkKind.unmetered)),
    ...overrides,
  ]);
  addTearDown(() async {
    // Let queries and syncs a test started finish before pulling the rug.
    await Future<void>.delayed(const Duration(milliseconds: 50));
    c.dispose();
    if (db == null) await database.close();
  });
  return c;
}

/// Wait for [ok], up to 5 s.
Future<void> until(bool Function() ok, {String? reason}) async {
  for (var i = 0; i < 250 && !ok(); i++) {
    await Future<void>.delayed(const Duration(milliseconds: 20));
  }
  expect(ok(), isTrue, reason: reason);
}
