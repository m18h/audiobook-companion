import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../features/book_detail/presentation/book_detail_screen.dart';
import '../features/book_detail/presentation/chapter_screen.dart';
import '../features/connect/presentation/connect_screen.dart';
import '../features/entities/presentation/character_screen.dart';
import '../features/library/presentation/library_screen.dart';
import '../features/onboarding/presentation/onboarding_screen.dart';
import '../features/pipeline/presentation/queue_screen.dart';
import '../features/player/presentation/player_screen.dart';
import '../features/settings/application/settings_controller.dart';
import '../features/settings/presentation/settings_screen.dart';
import 'shell.dart';

part 'router.g.dart';

@Riverpod(keepAlive: true)
GoRouter router(Ref ref) {
  final refresh = ValueNotifier(0);
  ref.onDispose(refresh.dispose);
  ref.listen(
    settingsControllerProvider.select((s) => (s.connected, s.onboarded)),
    (_, _) => refresh.value++,
  );

  final router = GoRouter(
    // Mock-phase dev convenience: jump straight to a screen for inspection.
    initialLocation:
        const String.fromEnvironment('MOCK_START', defaultValue: '/library'),
    refreshListenable: refresh,
    debugLogDiagnostics: kDebugMode,
    redirect: (context, state) {
      final s = ref.read(settingsControllerProvider);
      final loc = state.matchedLocation;
      if (!s.connected) return loc == '/connect' ? null : '/connect';
      if (!s.onboarded) return loc == '/onboarding' ? null : '/onboarding';
      if (loc == '/connect' || loc == '/onboarding') return '/library';
      return null;
    },
    routes: [
      GoRoute(path: '/connect', builder: (_, _) => const ConnectScreen()),
      GoRoute(
          path: '/onboarding', builder: (_, _) => const OnboardingScreen()),
      GoRoute(
        path: '/player',
        pageBuilder: (_, state) => CustomTransitionPage(
          key: state.pageKey,
          fullscreenDialog: true,
          child: const PlayerScreen(),
          transitionsBuilder: (_, anim, _, child) => SlideTransition(
            position: Tween(begin: const Offset(0, 1), end: Offset.zero)
                .animate(
                    CurvedAnimation(parent: anim, curve: Curves.easeOutCubic)),
            child: child,
          ),
        ),
      ),
      StatefulShellRoute.indexedStack(
        builder: (_, _, shell) => AppShell(shell: shell),
        branches: [
          StatefulShellBranch(routes: [
            GoRoute(
              path: '/library',
              builder: (_, _) => const LibraryScreen(),
              routes: [
                GoRoute(
                  path: 'book/:bookId',
                  builder: (_, state) => BookDetailScreen(
                    bookId: state.pathParameters['bookId']!,
                    initialTab: state.uri.queryParameters['tab'],
                  ),
                  routes: [
                    GoRoute(
                      path: 'character/:entityId',
                      builder: (_, state) => CharacterScreen(
                        bookId: state.pathParameters['bookId']!,
                        entityId: state.pathParameters['entityId']!,
                      ),
                    ),
                    GoRoute(
                      path: 'chapter/:chapterIdx',
                      builder: (_, state) => ChapterScreen(
                        bookId: state.pathParameters['bookId']!,
                        chapterIdx:
                            int.parse(state.pathParameters['chapterIdx']!),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ]),
          StatefulShellBranch(routes: [
            GoRoute(path: '/queue', builder: (_, _) => const QueueScreen()),
          ]),
          StatefulShellBranch(routes: [
            GoRoute(
                path: '/settings', builder: (_, _) => const SettingsScreen()),
          ]),
        ],
      ),
    ],
  );
  ref.onDispose(router.dispose);
  return router;
}
