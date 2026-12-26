import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../features/settings/application/settings_controller.dart';
import 'abs_api.dart';
import 'token_controller.dart';

part 'abs_http.g.dart';

Dio plainDio() => Dio(BaseOptions(
      connectTimeout: const Duration(seconds: 10),
      receiveTimeout: const Duration(seconds: 30),
      // Never log request/response bodies here — they can carry credentials.
    ));

/// Authenticated dio for the connected server (a Companion server fronting
/// ABS, or ABS itself): Bearer token on every request + single-flight
/// refresh-on-401 with one retry.
@Riverpod(keepAlive: true)
Dio absDio(Ref ref) {
  final baseUrl =
      ref.watch(settingsControllerProvider.select((s) => s.serverUrl));
  final dio = Dio(BaseOptions(
    baseUrl: baseUrl == null ? '' : normalizeServerUrl(baseUrl),
    connectTimeout: const Duration(seconds: 10),
    receiveTimeout: const Duration(seconds: 30),
  ));
  dio.interceptors.add(AbsAuthInterceptor(ref));
  return dio;
}

@Riverpod(keepAlive: true)
AbsApi absApi(Ref ref) => AbsApi(ref.watch(absDioProvider));

/// Attaches the ABS access token and refreshes it on 401. A Companion server
/// answers 401 only when ABS rejected the token.
class AbsAuthInterceptor extends Interceptor {
  AbsAuthInterceptor(this._ref);

  final Ref _ref;

  /// Single-flight refresh: concurrent 401s await the same attempt.
  Future<String?>? _refreshing;

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    final access = _ref.read(tokenControllerProvider)?.access;
    if (access != null) {
      options.headers['Authorization'] = 'Bearer $access';
    }
    handler.next(options);
  }

  @override
  Future<void> onError(
      DioException err, ErrorInterceptorHandler handler) async {
    final status = err.response?.statusCode;
    final alreadyRetried = err.requestOptions.extra['authRetried'] == true;
    if (status != 401 || alreadyRetried) {
      handler.next(err);
      return;
    }
    final String? newAccess;
    try {
      newAccess = await (_refreshing ??= _refresh().whenComplete(() {
        _refreshing = null;
      }));
    } on DioException catch (e) {
      // Server down mid-refresh says nothing about the session: surface the
      // outage and stay signed in.
      handler.next(e);
      return;
    }
    if (newAccess == null) {
      // Refresh failed: session is over. Clear credentials; the router's
      // redirect sends the user back to Connect.
      await _ref.read(tokenControllerProvider.notifier).clear();
      _ref.read(settingsControllerProvider.notifier).signOut();
      handler.next(err);
      return;
    }
    try {
      final opts = err.requestOptions;
      opts.headers['Authorization'] = 'Bearer $newAccess';
      opts.extra['authRetried'] = true;
      final response = await plainDio().fetch<dynamic>(opts);
      handler.resolve(response);
    } on DioException catch (e) {
      handler.next(e);
    }
  }

  /// New access token, or null when the session is over. Throws
  /// [DioException] when the server couldn't answer.
  Future<String?> _refresh() async {
    final tokens = _ref.read(tokenControllerProvider);
    final refresh = tokens?.refresh;
    final baseUrl =
        _ref.read(settingsControllerProvider.select((s) => s.serverUrl));
    if (refresh == null || baseUrl == null) return null;
    try {
      final res = await plainDio().post<Map<String, dynamic>>(
        '${normalizeServerUrl(baseUrl)}/auth/refresh',
        options: Options(headers: {'x-refresh-token': refresh}),
      );
      final user = res.data?['user'] as Map<String, dynamic>?;
      final access = user?['accessToken'] as String?;
      if (access == null || access.isEmpty) return null;
      await _ref.read(tokenControllerProvider.notifier).setTokens(
            access: access,
            refresh: user?['refreshToken'] as String?,
          );
      return access;
    } on DioException catch (e) {
      final code = e.response?.statusCode;
      if (code == 401 || code == 403) return null;
      rethrow;
    } catch (_) {
      return null;
    }
  }
}
