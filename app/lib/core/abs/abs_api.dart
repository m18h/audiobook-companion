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
  /// and returns the user incl. mediaProgress. Ideal boot call.
  Future<AbsLoginResult> authorize() async {
    try {
      final res = await _dio.post<Map<String, dynamic>>('/api/authorize');
      return AbsLoginResult.fromJson(res.data!);
    } on DioException catch (e) {
      throw mapDioError(e);
    } on FormatException catch (e) {
      throw AbsApiException(AbsFailureKind.invalid, e.message);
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

  /// Cover URL (auth required — send the Bearer header alongside).
  /// `ts` enables long-lived server cache headers keyed to updatedAt.
  static String coverUrl(String baseUrl, String itemId,
          {int width = 400, int? updatedAt}) =>
      '$baseUrl/api/items/$itemId/cover?width=$width'
      '${updatedAt != null ? '&ts=$updatedAt' : ''}';
}
