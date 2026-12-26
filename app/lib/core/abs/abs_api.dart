import 'dart:io';

import 'package:dio/dio.dart';

import 'abs_dtos.dart';

enum AbsFailureKind { network, tls, unauthorized, notFound, server, invalid }

class AbsApiException implements Exception {
  const AbsApiException(this.kind, this.message);

  final AbsFailureKind kind;
  final String message;

  @override
  String toString() => 'AbsApiException(${kind.name}): $message';
}

/// Normalize a user-entered server address: default to https when no scheme
/// is given, strip trailing slashes, reject embedded credentials.
String normalizeServerUrl(String input) {
  var url = input.trim();
  if (url.isEmpty) throw const AbsApiException(AbsFailureKind.invalid, 'Empty URL');
  if (!url.contains('://')) url = 'https://$url';
  final uri = Uri.tryParse(url);
  if (uri == null || (uri.scheme != 'http' && uri.scheme != 'https')) {
    throw const AbsApiException(
        AbsFailureKind.invalid, 'Use an http:// or https:// address');
  }
  if (uri.userInfo.isNotEmpty) {
    throw const AbsApiException(
        AbsFailureKind.invalid, 'Remove credentials from the URL');
  }
  return url.replaceAll(RegExp(r'/+$'), '');
}

AbsApiException mapDioError(DioException e) {
  final code = e.response?.statusCode;
  if (code == 401 || code == 403) {
    return const AbsApiException(AbsFailureKind.unauthorized, 'Not authorized');
  }
  if (code == 404) {
    return const AbsApiException(AbsFailureKind.notFound, 'Not found');
  }
  if (code != null && code >= 500) {
    return AbsApiException(AbsFailureKind.server, 'Server error ($code)');
  }
  final msg = '${e.error ?? e.message}';
  if (msg.contains('HandshakeException') || msg.contains('CERTIFICATE')) {
    return const AbsApiException(
        AbsFailureKind.tls, 'Secure connection failed');
  }
  return const AbsApiException(AbsFailureKind.network, 'Server unreachable');
}

/// Thin client over the ABS HTTP API. Authenticated calls go through a dio
/// that carries the Bearer token + refresh-on-401 (see abs_http.dart).
class AbsApi {
  AbsApi(this._dio);

  final Dio _dio;

  /// POST {base}/login — unauthenticated; pass a plain dio.
  /// `x-return-tokens` asks the server to put the refresh token in the body
  /// (mobile clients can't read the HttpOnly cookie).
  static Future<AbsLoginResult> login(
    Dio dio, {
    required String baseUrl,
    required String username,
    required String password,
  }) async {
    try {
      final res = await dio.post<Map<String, dynamic>>(
        '$baseUrl/login',
        data: {'username': username, 'password': password},
        options: Options(headers: {'x-return-tokens': 'true'}),
      );
      return AbsLoginResult.fromJson(res.data!);
    } on DioException catch (e) {
      throw mapDioError(e);
    } on FormatException catch (e) {
      throw AbsApiException(AbsFailureKind.invalid, e.message);
    }
  }

  /// POST /api/authorize — validates the stored token (POST-only; a GET 404s)
  /// and returns the user's progress in every book. ABS 3 sends no token
  /// back, so this is not a login response.
  Future<List<AbsMediaProgress>> authorize() async {
    try {
      final res = await _dio.post<Map<String, dynamic>>('/api/authorize');
      _noteClock(res);
      return AbsMediaProgress.listOf(
          res.data?['user'] as Map<String, dynamic>? ?? const {});
    } on DioException catch (e) {
      throw mapDioError(e);
    }
  }

  Future<List<AbsLibrary>> libraries() async {
    try {
      final res = await _dio.get<Map<String, dynamic>>('/api/libraries');
      return [
        for (final l in (res.data?['libraries'] as List? ?? const []))
          AbsLibrary.fromJson(l as Map<String, dynamic>),
      ];
    } on DioException catch (e) {
      throw mapDioError(e);
    }
  }

  Future<List<AbsItemSummary>> libraryItems(String libraryId) async {
    try {
      final res = await _dio.get<Map<String, dynamic>>(
        '/api/libraries/$libraryId/items',
        queryParameters: {
          'limit': 0,
          'minified': 1,
          'sort': 'media.metadata.title',
        },
      );
      return [
        for (final r in (res.data?['results'] as List? ?? const []))
          AbsItemSummary.fromJson(r as Map<String, dynamic>),
      ];
    } on DioException catch (e) {
      throw mapDioError(e);
    }
  }

  Future<AbsItemDetail> item(String itemId) async {
    try {
      final res = await _dio.get<Map<String, dynamic>>(
        '/api/items/$itemId',
        queryParameters: {'expanded': 1},
      );
      return AbsItemDetail.fromJson(res.data!);
    } on DioException catch (e) {
      throw mapDioError(e);
    }
  }

  /// Stream an audio file to [savePath] (authed; resumable later).
  Future<void> downloadFile(
    String itemId,
    String ino,
    String savePath, {
    void Function(int received, int total)? onProgress,
  }) async {
    try {
      await _dio.download(
        '/api/items/$itemId/file/$ino',
        savePath,
        onReceiveProgress: onProgress,
      );
    } on DioException catch (e) {
      throw mapDioError(e);
    }
  }

  /// Like [downloadFile], but continues [part] where an earlier attempt
  /// stopped.
  Future<void> downloadResumable(
    String itemId,
    String ino,
    File part, {
    CancelToken? cancel,
    void Function(int received)? onProgress,
  }) async {
    var received = await part.exists() ? await part.length() : 0;
    try {
      final res = await _dio.get<ResponseBody>(
        '/api/items/$itemId/file/$ino',
        cancelToken: cancel,
        options: Options(
          responseType: ResponseType.stream,
          headers: {if (received > 0) 'Range': 'bytes=$received-'},
        ),
      );
      // 200 = the server sent the whole file again.
      if (res.statusCode != 206) received = 0;
      final total = _totalBytes(res.headers);
      final out = await part.open(
          mode: received == 0 ? FileMode.write : FileMode.append);
      try {
        await for (final chunk in res.data!.stream) {
          await out.writeFrom(chunk);
          received += chunk.length;
          onProgress?.call(received);
        }
      } finally {
        await out.close();
      }
      if (total != null && received != total) throw _interrupted;
    } on DioException catch (e) {
      if (CancelToken.isCancel(e)) rethrow;
      // 416: nothing follows what we have. Complete, or a different file.
      if (e.response?.statusCode == 416) {
        if (_totalBytes(e.response!.headers) == received) return;
        await part.delete();
        throw _interrupted;
      }
      throw mapDioError(e);
    } on HttpException {
      throw _interrupted;
    } on SocketException {
      throw _interrupted;
    }
  }

  static const _interrupted = AbsApiException(
      AbsFailureKind.network, 'The download was interrupted.');

  /// Size of the whole file: `Content-Range: bytes 5-9/10`, else the length.
  static int? _totalBytes(Headers h) =>
      int.tryParse(h.value('content-range')?.split('/').last ?? '') ??
      int.tryParse(h.value('content-length') ?? '');

  /// Audio file URL (auth required — send the Bearer header alongside).
  static String fileUrl(String baseUrl, String itemId, String ino) =>
      '$baseUrl/api/items/$itemId/file/$ino';

  /// The caller's progress in one book; null when they never started it.
  Future<AbsMediaProgress?> mediaProgress(String itemId) async {
    try {
      final res =
          await _dio.get<Map<String, dynamic>>('/api/me/progress/$itemId');
      _noteClock(res);
      return AbsMediaProgress.fromJson(res.data!);
    } on DioException catch (e) {
      if (e.response?.statusCode == 404) return null;
      throw mapDioError(e);
    }
  }

  /// Set finished/unread. ABS keeps [updatedAt] (its clock) as the time of
  /// the change, except on a book it has no progress for yet.
  Future<void> setFinished(
    String itemId, {
    required bool finished,
    required int durationMs,
    required int updatedAt,
  }) async {
    try {
      await _dio.patch<void>('/api/me/progress/$itemId', data: {
        'isFinished': finished,
        'currentTime': finished ? durationMs / 1000 : 0,
        'progress': finished ? 1 : 0,
        'duration': durationMs / 1000,
        'lastUpdate': updatedAt,
      });
    } on DioException catch (e) {
      throw mapDioError(e);
    }
  }

  /// Hand over listening sessions, NEWEST FIRST: ABS stamps the first
  /// progress of a book with its own clock and then ignores anything older.
  /// Returns session id → accepted; false means ABS will never take it.
  Future<Map<String, bool>> syncLocalSessions(
    List<AbsLocalSession> sessions, {
    required String deviceId,
  }) async {
    try {
      final res = await _dio.post<Map<String, dynamic>>(
        '/api/session/local-all',
        data: {
          'deviceInfo': {'deviceId': deviceId, 'clientName': 'Audiobook Companion'},
          'sessions': [for (final s in sessions) s.toJson()],
        },
      );
      _noteClock(res);
      return {
        for (final r in (res.data?['results'] as List? ?? const []))
          (r as Map<String, dynamic>)['id'] as String:
              r['success'] as bool? ?? false,
      };
    } on DioException catch (e) {
      throw mapDioError(e);
    }
  }

  /// How far the server's clock is ahead of this device's. ABS compares
  /// timestamps to decide which device listened last, so a wrong phone clock
  /// would lose listening. Under 5 s is noise (`Date` has 1 s resolution).
  int serverClockAheadMs = 0;

  void _noteClock(Response<dynamic> res) {
    final date = res.headers.value(HttpHeaders.dateHeader);
    if (date == null) return;
    try {
      final ahead = HttpDate.parse(date).millisecondsSinceEpoch -
          DateTime.now().millisecondsSinceEpoch;
      serverClockAheadMs = ahead.abs() < 5000 ? 0 : ahead;
    } on FormatException {
      // Unreadable header: keep the last estimate.
    }
  }

  /// Cover URL (auth required — send the Bearer header alongside).
  /// `ts` enables long-lived server cache headers keyed to updatedAt.
  static String coverUrl(String baseUrl, String itemId,
          {int width = 400, int? updatedAt}) =>
      '$baseUrl/api/items/$itemId/cover?width=$width'
      '${updatedAt != null ? '&ts=$updatedAt' : ''}';
}
