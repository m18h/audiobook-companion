import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../core/design_system/neo_tokens.dart';
import '../core/design_system/widgets/diorama_mark.dart';
import '../core/design_system/widgets/neo_widgets.dart';
import '../core/utils/mock_flags.dart';
import '../features/library/application/library_providers.dart';
import '../features/pipeline/application/pipeline_controller.dart';
import '../features/player/presentation/docked_player_bar.dart';
import '../features/player/presentation/mini_player.dart';

/// Breakpoint above which the sidebar + docked player layout is used.
const kWideBreakpoint = 900.0;

class AppShell extends StatelessWidget {
  const AppShell({super.key, required this.shell});

  final StatefulNavigationShell shell;

  @override
  Widget build(BuildContext context) {
    final wide = MediaQuery.sizeOf(context).width >= kWideBreakpoint;
    return wide ? _WideShell(shell: shell) : _PhoneShell(shell: shell);
  }
}

// --- Phone: bottom tab bar + mini player -------------------------------------

class _PhoneShell extends StatelessWidget {
  const _PhoneShell({required this.shell});

  final StatefulNavigationShell shell;

  @override
  Widget build(BuildContext context) {
    final neo = context.neo;
    return Scaffold(
      body: Stack(
        children: [
          Positioned.fill(child: shell),
          const Positioned(
            left: 12,
            right: 12,
            bottom: 8,
            child: MiniPlayer(),
          ),
        ],
      ),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: neo.bg,
          border: Border(top: BorderSide(color: neo.ink, width: 1.5)),
        ),
        child: SafeArea(
          top: false,
          child: SizedBox(
            height: 62,
            child: Row(
              children: [
                _TabItem(
                  label: 'Library',
                  selected: shell.currentIndex == 0,
                  onTap: () => shell.goBranch(0, initialLocation: true),
                ),
                _TabItem(
                  label: 'Queue',
                  selected: shell.currentIndex == 1,
                  onTap: () => shell.goBranch(1, initialLocation: true),
                ),
                _TabItem(
                  label: 'Settings',
                  selected: shell.currentIndex == 2,
                  onTap: () => shell.goBranch(2, initialLocation: true),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Neo-brutalist tab: text-only labels, always visible. The selected tab is
/// an ink-filled pill with a hard accent shadow, matching NeoSegmented and
/// the sidebar nav; unselected tabs are muted text.
class _TabItem extends StatelessWidget {
  const _TabItem({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final neo = context.neo;
    final reduceMotion = MediaQuery.of(context).disableAnimations;
    return Expanded(
      child: Semantics(
        button: true,
        selected: selected,
        label: label,
        child: GestureDetector(
          onTap: onTap,
          behavior: HitTestBehavior.opaque,
          child: Center(
            child: AnimatedContainer(
              duration: Duration(milliseconds: reduceMotion ? 0 : 160),
              curve: Curves.easeOutCubic,
              padding:
                  const EdgeInsets.symmetric(horizontal: 16, vertical: 9),
              decoration: BoxDecoration(
                color: selected ? neo.ink : Colors.transparent,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: selected ? neo.ink : Colors.transparent,
                  width: 1.2,
                ),
                boxShadow: selected
                    ? [BoxShadow(color: neo.accent, offset: const Offset(2, 2))]
                    : null,
              ),
              child: Text(
                label,
                style: neo.display(14,
                    weight: selected ? FontWeight.w600 : FontWeight.w500,
                    color: selected ? neo.bg : neo.muted),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// --- Wide: sidebar + docked player bar ----------------------------------------

class _WideShell extends ConsumerWidget {
  const _WideShell({required this.shell});

  final StatefulNavigationShell shell;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final neo = context.neo;
    return Scaffold(
      body: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            width: 232,
            decoration: BoxDecoration(
              border: Border(right: BorderSide(color: neo.ink, width: 1.5)),
            ),
            child: _Sidebar(shell: shell),
          ),
          Expanded(
            child: Stack(
              children: [
                Positioned.fill(
                  child: Padding(
                    // The docked player bar is demo-only until streaming.
                    padding:
                        EdgeInsets.only(bottom: playbackEnabled ? 92 : 0),
                    child: shell,
                  ),
                ),
                const Positioned(
                  left: 16,
                  right: 16,
                  bottom: 16,
                  child: DockedPlayerBar(),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Sidebar extends ConsumerWidget {
  const _Sidebar({required this.shell});

  final StatefulNavigationShell shell;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final neo = context.neo;
    final bookCount = ref.watch(allBooksProvider).value?.length ?? 0;
    final queue = ref.watch(pipelineControllerProvider);
    final queueCount =
        (queue.current == null ? 0 : 1) + queue.upNextBookIds.length;
    final currentBook = queue.current == null
        ? null
        : ref.watch(bookByIdProvider(queue.current!.bookId)).value;

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Row(children: [
              DioramaMark(size: 34),
              SizedBox(width: 10),
              DioramaWordmark(fontSize: 19),
            ]),
            const SizedBox(height: 28),
            _NavItem(
              label: 'Library',
              badge: '$bookCount',
              selected: shell.currentIndex == 0,
              onTap: () => shell.goBranch(0, initialLocation: true),
            ),
            _NavItem(
              label: 'Queue',
              badge: '$queueCount',
              selected: shell.currentIndex == 1,
              onTap: () => shell.goBranch(1, initialLocation: true),
            ),
            _NavItem(
              label: 'Settings',
              selected: shell.currentIndex == 2,
              onTap: () => shell.goBranch(2, initialLocation: true),
            ),
            const Spacer(),
            if (queue.current != null)
              NeoCard(
                padding: const EdgeInsets.all(12),
                onTap: () => shell.goBranch(1),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('PROCESSING ON THIS DEVICE', style: neo.mono(9)),
                    const SizedBox(height: 6),
                    Text(
                      currentBook?.title ?? '',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: neo.display(13, weight: FontWeight.w600),
                    ),
                    const SizedBox(height: 8),
                    NeoProgressBar(
                        value: queue.current!.progress / 100, height: 8),
                    const SizedBox(height: 6),
                    Text(queue.current!.statusLine,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: neo.body(11, color: neo.muted)),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  const _NavItem({
    required this.label,
    required this.selected,
    required this.onTap,
    this.badge,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;
  final String? badge;

  @override
  Widget build(BuildContext context) {
    final neo = context.neo;
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          decoration: BoxDecoration(
            color: selected ? neo.ink : Colors.transparent,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Row(
            children: [
              Expanded(
                child: Text(label,
                    style: neo.display(14,
                        weight: FontWeight.w500,
                        color: selected ? neo.bg : neo.ink)),
              ),
              if (badge != null)
                Text(badge!,
                    style: neo.mono(10,
                        color: selected ? neo.bg : neo.muted)),
            ],
          ),
        ),
      ),
    );
  }
}
