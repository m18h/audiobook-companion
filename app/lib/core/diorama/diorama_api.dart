import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../features/settings/application/settings_controller.dart';
import '../abs/abs_http.dart';

part 'diorama_api.g.dart';

/// The server could not be reached (network, timeout, or a 502/503/504
/// from it or a proxy) — the cue for on-device fallback.
class DioramaUnreachable implements Exception {
  const DioramaUnreachable(this.message);

  final String message;

  @override
  String toString() => 'DioramaUnreachable: $message';
}

/// The server answered, but refused or returned something unusable.
class DioramaApiException implements Exception {
  const DioramaApiException(this.message, {this.statusCode});

  final String message;
  final int? statusCode;

  @override
  String toString() => 'DioramaApiException($statusCode): $message';
}

class DioramaHealth {
  const DioramaHealth({
    required this.version,
    required this.transcriber,
    required this.geminiConfigured,
  });

  final String version;
  final String transcriber;
  final bool geminiConfigured;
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

/// Thin REST client for the self-hosted Diorama server (contract:
/// server/API.md). Authenticates with the user's ABS token via
/// [AbsAuthInterceptor].
class DioramaApi {
  DioramaApi(this._dio, this.baseUrl);

  final Dio _dio;
  final String baseUrl;

  /// Unauthenticated reachability probe (also used to vet a URL before
  /// saving it).
  static Future<DioramaHealth> probe(String baseUrl) async {
    try {
      final res = await plainDio().get<Map<String, dynamic>>('$baseUrl/healthz');
      return _health(_body(res.data));
    } on DioException catch (e) {
      throw _map(e);
    }
  }

  Future<DioramaHealth> health() => probe(baseUrl);

  Future<ServerStatus> status() async {
    final m = await _get('/api/status');
    return ServerStatus(
      paused: _bool(m, 'paused'),
      activity: _strOrNull(m, 'activity'),
      transcriber: _str(m, 'transcriber'),
      geminiConfigured: _bool(m, 'geminiConfigured'),
      books: [for (final b in _list(m, 'books')) _book(b)],
    );
  }

  Future<ServerBook> process(String bookId, {required String artStyle}) async =>
      _book(await _post('/api/books/${Uri.encodeComponent(bookId)}/process',
          {'artStyle': artStyle}));

  /// [scope] is `all` (wipe + re-run) or `images` (redraw art only).
  Future<ServerBook> reprocess(String bookId,
          {required String scope, required String artStyle}) async =>
      _book(await _post('/api/books/${Uri.encodeComponent(bookId)}/reprocess',
          {'scope': scope, 'artStyle': artStyle}));

  Future<bool> setPaused(bool paused) async => _bool(
      await _post(paused ? '/api/pipeline/pause' : '/api/pipeline/resume',
          const {}),
      'paused');

  Future<CompanionDelta> companion(String bookId,
      {String? epoch, int? since}) async {
    final m = await _get('/api/books/${Uri.encodeComponent(bookId)}/companion',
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
      '$baseUrl/api/books/${Uri.encodeComponent(bookId)}/images/'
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
      return DioramaUnreachable(e.message ?? e.type.name);
    }
    final data = e.response?.data;
    final msg = data is Map && data['error'] is String
        ? data['error'] as String
        : 'HTTP $code';
    return DioramaApiException(msg, statusCode: code);
  }

  static Map<String, dynamic> _body(Map<String, dynamic>? data) =>
      data ?? (throw const DioramaApiException('Empty response'));

  static DioramaHealth _health(Map<String, dynamic> m) => DioramaHealth(
        version: _str(m, 'version'),
        transcriber: _str(m, 'transcriber'),
        geminiConfigured: _bool(m, 'geminiConfigured'),
      );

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
Never _bad(String k) => throw DioramaApiException('Malformed field "$k"');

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

/// Null when no Diorama server is configured — everything then runs on
/// this device.
@Riverpod(keepAlive: true)
DioramaApi? dioramaApi(Ref ref) {
  final url =
      ref.watch(settingsControllerProvider.select((s) => s.dioramaServerUrl));
  if (url == null) return null;
  final dio = Dio(BaseOptions(
    connectTimeout: const Duration(seconds: 6),
    receiveTimeout: const Duration(seconds: 60),
  ));
  dio.interceptors.add(AbsAuthInterceptor(ref));
  return DioramaApi(dio, url);
}
