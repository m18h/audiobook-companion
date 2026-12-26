import 'dart:convert';
import 'dart:io';

import 'package:audiobook_companion/core/abs/abs_api.dart';
import 'package:audiobook_companion/core/abs/abs_http.dart';
import 'package:audiobook_companion/core/abs/token_controller.dart';
import 'package:audiobook_companion/core/db/app_database.dart';
import 'package:audiobook_companion/core/db/db_provider.dart';
import 'package:audiobook_companion/core/companion/companion_api.dart';
import 'package:audiobook_companion/core/storage/secure_store.dart';
import 'package:audiobook_companion/features/connect/application/connect_service.dart';
import 'package:audiobook_companion/features/player/application/playback_providers.dart';
import 'package:audiobook_companion/features/settings/application/settings_controller.dart';
import 'package:audiobook_companion/features/settings/domain/app_settings.dart';
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _MemoryStore extends SecureStore {
  @override
  Future<void> writeTokens(
      {required String access, required String? refresh}) async {}
  @override
  Future<void> deleteTokens() async {}
}

typedef _Reply = (int, Object);

/// Loopback server: "METHOD /path" → reply; everything else is a 404.
Future<(String, List<String>)> _serve(
    Map<String, _Reply Function(HttpRequest)> routes) async {
  final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
  addTearDown(() => server.close(force: true));
  final seen = <String>[];
  server.listen((req) async {
    final key = '${req.method} ${req.uri.path}';
    seen.add(key);
    await req.drain<void>();
    final (status, body) =
        routes[key]?.call(req) ?? (404, {'error': 'no such route'});
    req.response
      ..statusCode = status
      ..headers.contentType = ContentType.json
      ..write(jsonEncode(body));
    await req.response.close();
  });
  return ('http://127.0.0.1:${server.port}', seen);
}

Future<ProviderContainer> _container(
    {AppSettings settings = const AppSettings(), AuthTokens? tokens}) async {
  SharedPreferences.setMockInitialValues({});
  final prefs = await SharedPreferences.getInstance();
  final db = AppDatabase(NativeDatabase.memory());
  final c = ProviderContainer(overrides: [
    sharedPreferencesProvider.overrideWithValue(prefs),
    initialSettingsProvider.overrideWithValue(settings),
    initialTokensProvider.overrideWithValue(tokens),
    secureStoreProvider.overrideWithValue(_MemoryStore()),
    appDatabaseProvider.overrideWithValue(db),
    networkProvider.overrideWith((ref) => Stream.value(NetworkKind.unmetered)),
  ]);
  addTearDown(() async {
    c.dispose();
    await db.close();
  });
  return c;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  // The test binding stubs HTTP with 400s; these tests use a loopback server.
  setUp(() => HttpOverrides.global = null);

  _Reply login(HttpRequest _) => (
        200,
        {
          'user': {
            'id': 'u1',
            'username': 'michael',
            'accessToken': 'at',
            'refreshToken': 'rt',
            'mediaProgress': <Object>[],
          },
          'userDefaultLibraryId': 'lib1',
        }
      );
  _Reply libraries(HttpRequest _) => (
        200,
        {
          'libraries': [
            {'id': 'lib1', 'name': 'Books', 'mediaType': 'book'},
          ],
        }
      );

  group('connect', () {
    test('a Companion address is the only server the app needs', () async {
      final (url, seen) = await _serve({
        'GET /healthz': (_) => (200, {'app': 'audiobook-companion', 'ok': true}),
        'POST /login': login,
        'GET /api/libraries': libraries,
      });
      final c = await _container();
      await c
          .read(connectServiceProvider)
          .connect(rawUrl: url, username: 'michael', password: 'pw');

      final s = c.read(settingsControllerProvider);
      expect((s.connected, s.serverUrl, s.viaCompanion), (true, url, true));
      expect(c.read(companionApiProvider)!.baseUrl, url);
      expect(seen, containsAll(['POST /login', 'GET /api/libraries']));
    });

    test('an Audiobookshelf address keeps processing on this device',
        () async {
      final (url, _) = await _serve({
        'POST /login': login,
        'GET /api/libraries': libraries,
      });
      final c = await _container();
      await c
          .read(connectServiceProvider)
          .connect(rawUrl: url, username: 'michael', password: 'pw');

      expect(c.read(settingsControllerProvider).viaCompanion, isFalse);
      expect(c.read(companionApiProvider), isNull);
    });

    test('an outage is not mistaken for an Audiobookshelf server', () async {
      final (url, _) =
          await _serve({'GET /healthz': (_) => (502, <String, Object>{})});
      await expectLater(
          CompanionApi.detect(plainDio(), url),
          throwsA(isA<AbsApiException>()
              .having((e) => e.kind, 'kind', AbsFailureKind.server)));
    });
  });

  group('expired access token', () {
    Future<(ProviderContainer, List<String>)> signedIn(_Reply refresh) async {
      final (url, seen) = await _serve({
        for (final p in ['GET /api/libraries', 'GET /companion/status'])
          p: (req) => req.headers.value('authorization') == 'Bearer new'
              ? p.endsWith('status')
                  ? (
                      200,
                      {
                        'paused': false,
                        'activity': null,
                        'transcriber': 'gemini',
                        'geminiConfigured': true,
                        'books': <Object>[],
                      }
                    )
                  : libraries(req)
              : (401, {'error': 'expired'}),
        'POST /auth/refresh': (_) => refresh,
      });
      final c = await _container(
        settings: AppSettings(
            serverUrl: url, viaCompanion: true, connected: true),
        tokens: const AuthTokens(access: 'old', refresh: 'rt'),
      );
      return (c, seen);
    }

    test('ABS and Companion calls share one refresh', () async {
      final (c, seen) = await signedIn((
        200,
        {
          'user': {'accessToken': 'new', 'refreshToken': 'rt2'},
        }
      ));
      await Future.wait([
        c.read(absApiProvider).libraries(),
        c.read(companionApiProvider)!.status(),
      ]);
      expect(seen.where((r) => r == 'POST /auth/refresh'), hasLength(1));
      expect(c.read(tokenControllerProvider)!.refresh, 'rt2');
    });

    test('a rejected refresh signs out', () async {
      final (c, _) = await signedIn((401, {'error': 'Invalid refresh token'}));
      await expectLater(
          c.read(absApiProvider).libraries(), throwsA(isA<AbsApiException>()));
      expect(c.read(settingsControllerProvider).connected, isFalse);
      expect(c.read(tokenControllerProvider), isNull);
    });

    test('ABS being down during a refresh keeps the session', () async {
      final (c, _) = await signedIn(
          (502, {'error': 'Audiobookshelf is unreachable'}));
      await expectLater(
          c.read(absApiProvider).libraries(),
          throwsA(isA<AbsApiException>()
              .having((e) => e.kind, 'kind', AbsFailureKind.server)));
      expect(c.read(settingsControllerProvider).connected, isTrue);
      expect(c.read(tokenControllerProvider)!.access, 'old');
    });
  });
}
