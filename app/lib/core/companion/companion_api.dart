import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../features/settings/application/settings_controller.dart';
import '../abs/abs_api.dart';
import '../abs/abs_http.dart';

part 'companion_api.g.dart';

/// The server could not be reached (network, timeout, or a 502/503/504
/// from it or a proxy).
class CompanionUnreachable implements Exception {
  const CompanionUnreachable(this.message);

  final String message;

  @override
  String toString() => 'CompanionUnreachable: $message';
}

/// The server answered, but refused or returned something unusable.
class CompanionApiException implements Exception {
  const CompanionApiException(this.message, {this.statusCode});

  final String message;
  final int? statusCode;

  @override
  String toString() => 'CompanionApiException($statusCode): $message';
}

class ServerJob {
  const ServerJob({
    required this.id,
    required this.chapterIdx,
    required this.type,
    required this.state,
    required this.attempt,
    required this.error,
    required this.updatedAt,
  });

  final String id;
  final int chapterIdx;
  final String type;
  final String state;
  final int attempt;
  final String? error;
  final int updatedAt;
}

class ServerBook {
  const ServerBook({
    required this.bookId,
    required this.status,
    required this.error,
    required this.epoch,
    required this.rev,
    required this.jobs,
  });

  final String bookId;
  final String status;
  final String? error;
  final String epoch;
  final int rev;
  final List<ServerJob> jobs;

  bool get isActive => status == 'queued' || status == 'processing';
}

class ServerStatus {
  const ServerStatus({
    required this.paused,
    required this.activity,
    required this.transcriber,
    required this.geminiConfigured,
    required this.books,
  });

  final bool paused;
  final String? activity;
  final String transcriber;
  final bool geminiConfigured;
  final List<ServerBook> books;
}

/// One `/companion` delta. Rows stay as validated JSON maps — the sync
/// service maps them straight into Drift companions.
class CompanionDelta {
  const CompanionDelta({
    required this.epoch,
    required this.rev,
    required this.full,
    required this.chapters,
    required this.segments,
    required this.entities,
    required this.versions,
    required this.images,
  });

  final String epoch;
  final int rev;
  final bool full;
  final List<Map<String, dynamic>> chapters;
  final List<Map<String, dynamic>> segments;
  final List<Map<String, dynamic>> entities;
  final List<Map<String, dynamic>> versions;
  final List<Map<String, dynamic>> images;
}

/// Thin REST client for the Companion server's own routes (contract:
/// server/API.md). Pass the authed [absDio]: the user's ABS token is the
/// only credential.
class CompanionApi {
  CompanionApi(this._dio, this.baseUrl);

  final Dio _dio;
  final String baseUrl;

  /// Whether [baseUrl] is a Companion server, as opposed to an ABS server
  /// (unauthenticated; pass a plain dio). Throws [AbsApiException] when
  /// nothing usable answers, so an outage is never mistaken for "it's ABS".
  static Future<bool> detect(Dio dio, String baseUrl) async {
    try {
      final res = await dio.get<dynamic>('$baseUrl/healthz');
      final data = res.data;
      return data is Map && data['app'] == 'audiobook-companion';
    } on DioException catch (e) {
      final code = e.response?.statusCode;
      if (code == null || code >= 500) throw mapDioError(e);
      return false;
    }
  }

  Future<ServerStatus> status() async {
    final m = await _get('/companion/status');
    return ServerStatus(
      paused: _bool(m, 'paused'),
      activity: _strOrNull(m, 'activity'),
      transcriber: _str(m, 'transcriber'),
      geminiConfigured: _bool(m, 'geminiConfigured'),
      books: [for (final b in _list(m, 'books')) _book(b)],
    );
  }

  Future<ServerBook> process(String bookId, {required String artStyle}) async =>
      _book(await _post('/companion/books/${Uri.encodeComponent(bookId)}/process',
          {'artStyle': artStyle}));

  /// [scope] is `all` (wipe + re-run) or `images` (redraw art only).
  Future<ServerBook> reprocess(String bookId,
          {required String scope, required String artStyle}) async =>
      _book(await _post(
          '/companion/books/${Uri.encodeComponent(bookId)}/reprocess',
          {'scope': scope, 'artStyle': artStyle}));

  Future<bool> setPaused(bool paused) async => _bool(
      await _post(
          paused ? '/companion/pipeline/pause' : '/companion/pipeline/resume',
          const {}),
      'paused');

  Future<CompanionDelta> companion(String bookId,
      {String? epoch, int? since}) async {
    final m = await _get(
        '/companion/books/${Uri.encodeComponent(bookId)}/companion',
        query: {
          'epoch': ?epoch,
          if (epoch != null && since != null) 'since': '$since',
        });
    List<Map<String, dynamic>> rows(String k) =>
        _list(m, k, optional: true).toList(growable: false);
    return CompanionDelta(
      epoch: _str(m, 'epoch'),
      rev: _int(m, 'rev'),
      full: _bool(m, 'full'),
      chapters: rows('chapters'),
      segments: rows('segments'),
      entities: rows('entities'),
      versions: rows('versions'),
      images: rows('images'),
    );
  }

  String imageUrl(String bookId, String imageId) =>
      '$baseUrl/companion/books/${Uri.encodeComponent(bookId)}/images/'
      '${Uri.encodeComponent(imageId)}';

  // --- plumbing ---------------------------------------------------------------

  Future<Map<String, dynamic>> _get(String path,
      {Map<String, String>? query}) async {
    try {
      final res = await _dio.get<Map<String, dynamic>>('$baseUrl$path',
          queryParameters: query);
      return _body(res.data);
    } on DioException catch (e) {
      throw _map(e);
    }
  }

  Future<Map<String, dynamic>> _post(String path, Object body) async {
    try {
      final res =
          await _dio.post<Map<String, dynamic>>('$baseUrl$path', data: body);
      return _body(res.data);
    } on DioException catch (e) {
      throw _map(e);
    }
  }

  static Exception _map(DioException e) {
    final code = e.response?.statusCode;
    if (code == null || code == 502 || code == 503 || code == 504) {
      return CompanionUnreachable(e.message ?? e.type.name);
    }
    final data = e.response?.data;
    final msg = data is Map && data['error'] is String
        ? data['error'] as String
        : 'HTTP $code';
    return CompanionApiException(msg, statusCode: code);
  }

  static Map<String, dynamic> _body(Map<String, dynamic>? data) =>
      data ?? (throw const CompanionApiException('Empty response'));

  static ServerBook _book(Map<String, dynamic> m) => ServerBook(
        bookId: _str(m, 'bookId'),
        status: _str(m, 'status'),
        error: _strOrNull(m, 'error'),
        epoch: _str(m, 'epoch'),
        rev: _int(m, 'rev'),
        jobs: [
          for (final j in _list(m, 'jobs', optional: true))
            ServerJob(
              id: _str(j, 'id'),
              chapterIdx: _int(j, 'chapterIdx'),
              type: _str(j, 'type'),
              state: _str(j, 'state'),
              attempt: _int(j, 'attempt'),
              error: _strOrNull(j, 'error'),
              updatedAt: _int(j, 'updatedAt'),
            ),
        ],
      );
}

// Strict field readers: a malformed payload fails loudly instead of
// persisting half-parsed rows.
Never _bad(String k) => throw CompanionApiException('Malformed field "$k"');

String _str(Map<String, dynamic> m, String k) =>
    m[k] is String ? m[k] as String : _bad(k);

String? _strOrNull(Map<String, dynamic> m, String k) =>
    m[k] == null ? null : _str(m, k);

int _int(Map<String, dynamic> m, String k) =>
    m[k] is int ? m[k] as int : _bad(k);

bool _bool(Map<String, dynamic> m, String k) =>
    m[k] is bool ? m[k] as bool : _bad(k);

Iterable<Map<String, dynamic>> _list(Map<String, dynamic> m, String k,
    {bool optional = false}) {
  final v = m[k];
  if (v == null && optional) return const [];
  if (v is! List) _bad(k);
  return v.map((e) => e is Map<String, dynamic> ? e : _bad(k));
}

/// Public field readers for mapping [CompanionDelta] rows.
String rowStr(Map<String, dynamic> m, String k) => _str(m, k);
int rowInt(Map<String, dynamic> m, String k) => _int(m, k);
List<T> rowList<T>(Map<String, dynamic> m, String k) {
  final v = m[k];
  if (v is! List || v.any((e) => e is! T)) _bad(k);
  return v.cast<T>();
}

/// Null when connected straight to ABS — books then process on this device.
/// Shares [absDio] so both APIs refresh tokens through one single flight.
@Riverpod(keepAlive: true)
CompanionApi? companionApi(Ref ref) {
  final (url, via) = ref.watch(
      settingsControllerProvider.select((s) => (s.serverUrl, s.viaCompanion)));
  if (url == null || !via) return null;
  return CompanionApi(ref.watch(absDioProvider), url);
}
