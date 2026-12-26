import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:audiobook_companion/core/abs/abs_api.dart';
import 'package:audiobook_companion/core/abs/abs_dtos.dart';

/// Minimal fake adapter: route → (status, json body).
class _FakeAdapter implements HttpClientAdapter {
  _FakeAdapter(this.handler);

  final (int, Object) Function(RequestOptions options) handler;

  @override
  Future<ResponseBody> fetch(RequestOptions options,
      Stream<Uint8List>? requestStream, Future<void>? cancelFuture) async {
    final (status, body) = handler(options);
    return ResponseBody.fromString(
      jsonEncode(body),
      status,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

Dio _dioWith((int, Object) Function(RequestOptions) handler,
    {String base = 'https://abs.test'}) {
  final dio = Dio(BaseOptions(baseUrl: base));
  dio.httpClientAdapter = _FakeAdapter(handler);
  return dio;
}

void main() {
  group('normalizeServerUrl', () {
    test('defaults to https and strips trailing slashes', () {
      expect(normalizeServerUrl('abs.example.com/'),
          'https://abs.example.com');
      expect(normalizeServerUrl('http://abs.home.lan:13378'),
          'http://abs.home.lan:13378');
    });

    test('rejects bad schemes and embedded credentials', () {
      expect(() => normalizeServerUrl('ftp://x'), throwsA(isA<AbsApiException>()));
      expect(() => normalizeServerUrl('https://user:pw@x'),
          throwsA(isA<AbsApiException>()));
    });
  });

  group('login', () {
    test('parses accessToken, refreshToken and mediaProgress', () async {
      final dio = _dioWith((o) {
        expect(o.path, 'https://abs.test/login');
        expect(o.headers['x-return-tokens'], 'true');
        return (
          200,
          {
            'user': {
              'id': 'usr_1',
              'username': 'michael',
              'accessToken': 'at',
              'refreshToken': 'rt',
              'token': 'legacy',
              'mediaProgress': [
                {
                  'libraryItemId': 'li_1',
                  'currentTime': 16.278,
                  'duration': 1454.18,
                  'isFinished': false,
                  'lastUpdate': 1668120246620,
                },
              ],
            },
            'userDefaultLibraryId': 'lib_1',
          }
        );
      });
      final result = await AbsApi.login(dio,
          baseUrl: 'https://abs.test', username: 'michael', password: 'x');
      expect(result.accessToken, 'at');
      expect(result.refreshToken, 'rt');
      expect(result.userId, 'usr_1');
      expect(result.defaultLibraryId, 'lib_1');
      expect(result.mediaProgress.single.currentTimeMs, 16278);
      expect(result.mediaProgress.single.durationMs, 1454180);
    });

    test('falls back to the legacy user.token', () async {
      final dio = _dioWith((_) => (
            200,
            {
              'user': {'id': 'u', 'username': 'm', 'token': 'legacy'}
            }
          ));
      final result = await AbsApi.login(dio,
          baseUrl: 'https://abs.test', username: 'm', password: 'x');
      expect(result.accessToken, 'legacy');
      expect(result.refreshToken, isNull);
    });

    test('maps 401 to unauthorized', () async {
      final dio = _dioWith((_) => (401, {'error': 'Invalid'}));
      expect(
        () => AbsApi.login(dio,
            baseUrl: 'https://abs.test', username: 'm', password: 'x'),
        throwsA(isA<AbsApiException>()
            .having((e) => e.kind, 'kind', AbsFailureKind.unauthorized)),
      );
    });
  });

  test('libraries unwraps the nested array and filters by mediaType', () async {
    final api = AbsApi(_dioWith((_) => (
          200,
          {
            'libraries': [
              {'id': 'lib_books', 'name': 'Books', 'mediaType': 'book'},
              {'id': 'lib_pods', 'name': 'Pods', 'mediaType': 'podcast'},
            ]
          }
        )));
    final libs = await api.libraries();
    expect(libs.length, 2);
    expect(libs.where((l) => l.isBookLibrary).single.id, 'lib_books');
  });

  test('libraryItems parses minified results (duration s→ms)', () async {
    final api = AbsApi(_dioWith((o) {
      expect(o.queryParameters['minified'], 1);
      expect(o.queryParameters['limit'], 0);
      return (
        200,
        {
          'results': [
            {
              'id': 'li_1',
              'updatedAt': 1700000000000,
              'media': {
                'duration': 51600.5,
                'metadata': {
                  'title': 'The Salt Cartographer',
                  'authorName': 'Marisol Vane',
                  'seriesName': 'The Salt Charts',
                },
              },
            },
            {
              'id': 'li_2',
              'media': {
                'duration': 100.0,
                'metadata': {'title': 'Standalone', 'authorName': 'A', 'seriesName': ''},
              },
            },
          ],
          'total': 2,
        }
      );
    }));
    final items = await api.libraryItems('lib_books');
    expect(items.first.title, 'The Salt Cartographer');
    expect(items.first.durationMs, 51600500);
    expect(items.first.seriesName, 'The Salt Charts');
    expect(items.last.seriesName, isNull); // empty string → null
  });

  test('item parses chapters (global-timeline seconds) and series sequence',
      () async {
    final api = AbsApi(_dioWith((o) {
      expect(o.queryParameters['expanded'], 1);
      return (
        200,
        {
          'id': 'li_1',
          'updatedAt': 1,
          'media': {
            'duration': 7200.0,
            'chapters': [
              {'id': 0, 'start': 0, 'end': 2150.5, 'title': 'One'},
              {'id': 1, 'start': 2150.5, 'end': 4300.0, 'title': 'Two'},
            ],
            'metadata': {
              'title': 'T',
              'authors': [
                {'id': 'a1', 'name': 'Marisol Vane'}
              ],
              'series': [
                {'id': 's1', 'name': 'The Salt Charts', 'sequence': '2'}
              ],
              'description': 'desc',
            },
          },
        }
      );
    }));
    final detail = await api.item('li_1');
    expect(detail.chapters.length, 2);
    expect(detail.chapters[1].startMs, 2150500);
    expect(detail.seriesSequence, 2);
    expect(detail.summary.authorName, 'Marisol Vane');
    expect(detail.description, 'desc');
  });

  test('minified seriesName parsing splits name and sequence', () {
    expect(AbsItemSummary.parseSeriesName('The Salt Charts #2'),
        ('The Salt Charts', 2));
    expect(AbsItemSummary.parseSeriesName('The Salt Charts'),
        ('The Salt Charts', null));
    expect(AbsItemSummary.parseSeriesName('A #1.5, B #3'), ('A', 2));
    expect(AbsItemSummary.parseSeriesName(''), (null, null));
    expect(AbsItemSummary.parseSeriesName(null), (null, null));
  });

  test('coverUrl composes width and cache-busting ts', () {
    expect(
      AbsApi.coverUrl('https://abs.test', 'li_1', updatedAt: 99),
      'https://abs.test/api/items/li_1/cover?width=400&ts=99',
    );
  });
}
