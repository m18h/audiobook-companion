import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../core/abs/abs_api.dart';
import '../../../core/abs/abs_dtos.dart';
import '../../../core/abs/abs_http.dart';
import '../../../core/abs/token_controller.dart';
import '../../../core/db/db_provider.dart';
import '../../../core/diorama/diorama_api.dart';
import '../../../core/utils/mock_flags.dart';
import '../../library/application/library_providers.dart';
import '../../player/application/progress_controller.dart';
import '../../settings/application/settings_controller.dart';

part 'connect_service.g.dart';

@Riverpod(keepAlive: true)
ConnectService connectService(Ref ref) => ConnectService(ref);

class ConnectService {
  ConnectService(this._ref);

  final Ref _ref;

  /// [rawUrl] is normally a Diorama server, which proxies ABS; an ABS
  /// address works too (books then process on this device).
  ///
  /// Full real login: /login → tokens to secure storage → pick the first
  /// audiobook library → seed progress → persist settings (which flips the
  /// router to the app).
  Future<void> connect({
    required String rawUrl,
    required String username,
    required String password,
  }) async {
    final baseUrl = normalizeServerUrl(rawUrl);
    final viaDiorama = await DioramaApi.detect(plainDio(), baseUrl);
    final login = await AbsApi.login(
      plainDio(),
      baseUrl: baseUrl,
      username: username,
      password: password,
    );
    await _ref.read(tokenControllerProvider.notifier).setTokens(
          access: login.accessToken,
          refresh: login.refreshToken,
        );

    // Temporary authed dio (settings aren't persisted until the full
    // handshake succeeds, so absDio isn't configured yet).
    final dio = plainDio()
      ..options.baseUrl = baseUrl
      ..options.headers['Authorization'] = 'Bearer ${login.accessToken}';
    final libraries = await AbsApi(dio).libraries();
    final bookLibraries = libraries.where((l) => l.isBookLibrary).toList();
    final libraryId = bookLibraries
            .where((l) => l.id == login.defaultLibraryId)
            .firstOrNull
            ?.id ??
        bookLibraries.firstOrNull?.id;

    if (!viaDiorama) {
      await _ref.read(appDatabaseProvider).forgetActiveServerBooks();
    }
    _seedProgress(login.mediaProgress);
    _ref.read(settingsControllerProvider.notifier).connect(
          serverUrl: baseUrl,
          viaDiorama: viaDiorama,
          username: login.username.isNotEmpty ? login.username : username,
          userId: login.userId,
          libraryId: libraryId,
          allowInsecureHttp: baseUrl.startsWith('http://'),
        );
    _ref
        .read(settingsControllerProvider.notifier)
        .setLastBookId(_mostRecentBookId(login.mediaProgress));
    _ref.read(bookRepositoryProvider).invalidate();
    // Fresh LibrarySync so the new server's listing replaces any cache.
    _ref.invalidate(librarySyncProvider);
    _ref.invalidate(allBooksProvider);
  }

  /// Boot-time token validation: POST /api/authorize re-fetches the user and
  /// mediaProgress. Unauthorized (after the interceptor's refresh attempt)
  /// → sign out; network errors are tolerated (offline start).
  Future<void> bootAuthorize() async {
    if (mockSignedIn) return;
    final settings = _ref.read(settingsControllerProvider);
    final tokens = _ref.read(tokenControllerProvider);
    if (!settings.connected || settings.serverUrl == null) return;
    if (tokens == null) {
      _ref.read(settingsControllerProvider.notifier).signOut();
      return;
    }
    try {
      final result = await _ref.read(absApiProvider).authorize();
      _seedProgress(result.mediaProgress);
    } on AbsApiException catch (e) {
      if (e.kind == AbsFailureKind.unauthorized) {
        await _ref.read(tokenControllerProvider.notifier).clear();
        _ref.read(settingsControllerProvider.notifier).signOut();
      }
      // Network/server errors: stay signed in with local data.
    }
  }

  void _seedProgress(List<AbsMediaProgress> progress) {
    _ref.read(progressControllerProvider.notifier).mergeServer({
      for (final p in progress)
        if (p.libraryItemId.isNotEmpty)
          p.libraryItemId: (
            currentMs: p.currentTimeMs,
            lastUpdateMs: p.lastUpdate,
          ),
    });
  }

  String? _mostRecentBookId(List<AbsMediaProgress> progress) {
    AbsMediaProgress? best;
    for (final p in progress) {
      if (p.isFinished || p.libraryItemId.isEmpty) continue;
      if (best == null || p.lastUpdate > best.lastUpdate) best = p;
    }
    return best?.libraryItemId;
  }

  Future<void> signOut() async {
    await _ref.read(tokenControllerProvider.notifier).clear();
    _ref.read(settingsControllerProvider.notifier).signOut();
    _ref.read(bookRepositoryProvider).invalidate();
    // The cached shelf belongs to the signed-out server/account.
    await _ref.read(appDatabaseProvider).clearLibraryBooks();
  }
}

/// Fire-and-forget boot validation; watched once from the app root.
@Riverpod(keepAlive: true)
Future<void> bootAuthorize(Ref ref) =>
    ref.read(connectServiceProvider).bootAuthorize();
