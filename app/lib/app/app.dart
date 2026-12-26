import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/design_system/app_theme.dart';
import '../core/design_system/neo_tokens.dart';
import '../features/connect/application/connect_service.dart';
import '../features/pipeline/application/pipeline_service.dart';
import '../features/pipeline/application/server_sync.dart';
import '../features/player/application/download_controller.dart';
import '../features/player/application/play_sync.dart';
import '../features/player/application/player_controller.dart';
import '../features/settings/application/settings_controller.dart';
import '../features/settings/domain/app_settings.dart';
import 'router.dart';
import 'toast.dart';

class AudiobookCompanionApp extends ConsumerWidget {
  const AudiobookCompanionApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Validate the stored session against the server once per app start
    // (fire-and-forget; failures are handled inside).
    ref.watch(bootAuthorizeProvider);
    // Instantiate the pipeline early: resets orphaned jobs and resumes
    // unfinished processing after a crash/kill.
    ref.watch(pipelineServiceProvider);
    // Mirror the Companion server's queue + content (no-op without a server).
    ref.watch(serverSyncProvider.select((_) => null));
    // Riverpod pauses what a provider listens to while no widget watches it.
    // These must keep hearing the engine and the network on every screen.
    ref.watch(playerControllerProvider.select((_) => null));
    ref.watch(playSyncProvider);
    ref.watch(downloadControllerProvider.select((_) => null));
    final themePref =
        ref.watch(settingsControllerProvider.select((s) => s.themePref));
    final accentName =
        ref.watch(settingsControllerProvider.select((s) => s.accentName));
    final accent = NeoAccent.byName(accentName);
    return MaterialApp.router(
      title: 'Audiobook Companion',
      debugShowCheckedModeBanner: false,
      theme: buildTheme(brightness: Brightness.light, accent: accent),
      darkTheme: buildTheme(brightness: Brightness.dark, accent: accent),
      themeMode: switch (themePref) {
        ThemePref.light => ThemeMode.light,
        ThemePref.dark => ThemeMode.dark,
        ThemePref.system => ThemeMode.system,
      },
      routerConfig: ref.watch(routerProvider),
      builder: (context, child) => Stack(
        children: [
          ?child,
          const ToastOverlay(),
        ],
      ),
    );
  }
}
