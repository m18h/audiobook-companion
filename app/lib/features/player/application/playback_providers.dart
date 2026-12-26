import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../core/abs/abs_api.dart';
import '../../../core/abs/abs_http.dart';
import '../../../core/abs/token_controller.dart';
import '../../../core/db/db_provider.dart';
import '../../settings/application/settings_controller.dart';
import '../data/media_repository.dart';
import '../data/simulated_engine.dart';
import '../domain/playback_engine.dart';

part 'playback_providers.g.dart';

/// main.dart overrides this with the real engine.
@Riverpod(keepAlive: true)
PlaybackEngine playbackEngine(Ref ref) => SimulatedEngine();

@Riverpod(keepAlive: true)
MediaRepository mediaRepository(Ref ref) {
  final url = ref.watch(settingsControllerProvider.select((s) => s.serverUrl));
  return MediaRepository(
    ref.watch(appDatabaseProvider),
    ref.watch(absApiProvider),
    baseUrl: url == null ? '' : normalizeServerUrl(url),
    accessToken: () => ref.read(tokenControllerProvider)?.access,
  );
}

/// What the device is connected through. `unmetered` = Wi-Fi or cable.
enum NetworkKind { none, metered, unmetered }

@Riverpod(keepAlive: true)
Stream<NetworkKind> network(Ref ref) async* {
  final connectivity = Connectivity();
  NetworkKind kind(List<ConnectivityResult> r) =>
      r.contains(ConnectivityResult.wifi) ||
              r.contains(ConnectivityResult.ethernet)
          ? NetworkKind.unmetered
          : r.isEmpty || r.every((c) => c == ConnectivityResult.none)
              ? NetworkKind.none
              : NetworkKind.metered;
  yield kind(await connectivity.checkConnectivity());
  yield* connectivity.onConnectivityChanged.map(kind);
}
