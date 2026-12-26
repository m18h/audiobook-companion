import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/design_system/neo_tokens.dart';
import '../../../core/utils/formats.dart';
import '../../entities/application/companion_providers.dart';
import '../../library/application/library_providers.dart';
import '../../settings/application/settings_controller.dart';
import '../application/player_controller.dart';
import 'playing_art.dart';

/// The persistent bottom player bar on the wide (tablet/desktop) layout.
class DockedPlayerBar extends ConsumerWidget {
  const DockedPlayerBar({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final neo = context.neo;
    final player = ref.watch(playerControllerProvider);
    final bookId = player.bookId;
    if (bookId == null) return const SizedBox.shrink();
    final book = ref.watch(bookByIdProvider(bookId)).value;
    final chapter = ref.watch(chapterAtPositionProvider(bookId));
    final chapters = ref.watch(chaptersOfProvider(bookId)).value ?? const [];
    final skip = ref.watch(settingsControllerProvider.select((s) => s.skipSeconds));
    if (book == null) return const SizedBox.shrink();
    final controller = ref.read(playerControllerProvider.notifier);
    final duration = book.durationMs;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: neo.card,
        borderRadius: BorderRadius.circular(16),
        border: neo.border(),
        boxShadow: neo.shadow(3),
      ),
      child: Row(
        children: [
          GestureDetector(
            onTap: () => context.push('/player'),
            child: SizedBox(
                width: 48,
                height: 48,
                child: PlayingArt(book: book, chapter: chapter)),
          ),
          const SizedBox(width: 12),
          SizedBox(
            width: 180,
            child: GestureDetector(
              onTap: () => context.push('/player'),
              behavior: HitTestBehavior.opaque,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(chapter?.title ?? book.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: neo.display(14, weight: FontWeight.w600)),
                  Text(book.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: neo.body(11, color: neo.muted)),
                ],
              ),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _ScrubBar(
                  progress: duration == 0 ? 0 : player.positionMs / duration,
                  onScrub: (f) => controller.seekTo((f * duration).round()),
                ),
                const SizedBox(height: 6),
                Row(
                  children: [
                    Text(fmtHms(player.positionMs), style: neo.mono(10)),
                    const Spacer(),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 2),
                      decoration: BoxDecoration(
                        border: neo.border(1.2),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        '${chTag(chapter?.idx ?? 0)} / ${chapters.length}',
                        style: neo.mono(10, color: neo.ink),
                      ),
                    ),
                    const Spacer(),
                    Text('-${fmtHms(duration - player.positionMs)}',
                        style: neo.mono(10)),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(width: 16),
          _RoundControl(
              label: '−$skip', onTap: () => controller.skip(false)),
          const SizedBox(width: 8),
          GestureDetector(
            onTap: controller.toggle,
            child: Container(
              width: 56,
              height: 46,
              decoration: BoxDecoration(
                color: neo.accent,
                borderRadius: BorderRadius.circular(12),
                border: neo.border(),
                boxShadow: neo.shadowDown(3),
              ),
              child: PlayGlyph(
                  playing: player.playing, loading: player.loading, size: 24),
            ),
          ),
          const SizedBox(width: 8),
          _RoundControl(label: '+$skip', onTap: () => controller.skip(true)),
          const SizedBox(width: 14),
          GestureDetector(
            onTap: controller.cycleSpeed,
            child: Container(
              padding:
                  const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
              decoration: BoxDecoration(
                border: neo.border(1.2),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(_speedLabel(player.speed),
                  style: neo.display(13, weight: FontWeight.w600)),
            ),
          ),
        ],
      ),
    );
  }

  String _speedLabel(double s) =>
      s == s.roundToDouble() ? '${s.round()}×' : '$s×';
}

class _RoundControl extends StatelessWidget {
  const _RoundControl({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final neo = context.neo;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 46,
        height: 46,
        decoration: BoxDecoration(
          color: neo.card,
          shape: BoxShape.circle,
          border: neo.border(),
          boxShadow: neo.shadowDown(),
        ),
        alignment: Alignment.center,
        child: Text(label, style: neo.display(13, weight: FontWeight.w600)),
      ),
    );
  }
}

class _ScrubBar extends StatefulWidget {
  const _ScrubBar({required this.progress, required this.onScrub});

  final double progress;
  final ValueChanged<double> onScrub;

  @override
  State<_ScrubBar> createState() => _ScrubBarState();
}

class _ScrubBarState extends State<_ScrubBar> {
  /// Where the finger is, while dragging; only its end seeks.
  double? _dragged;

  @override
  Widget build(BuildContext context) {
    final neo = context.neo;
    final progress = _dragged ?? widget.progress;
    return LayoutBuilder(builder: (context, c) {
      double at(Offset local) => (local.dx / c.maxWidth).clamp(0.0, 1.0);
      return GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapUp: (d) => widget.onScrub(at(d.localPosition)),
        onHorizontalDragUpdate: (d) =>
            setState(() => _dragged = at(d.localPosition)),
        onHorizontalDragEnd: (_) {
          final to = _dragged;
          setState(() => _dragged = null);
          if (to != null) widget.onScrub(to);
        },
        onHorizontalDragCancel: () => setState(() => _dragged = null),
        child: SizedBox(
          height: 18,
          child: Center(
            child: Container(
              height: 7,
              decoration: BoxDecoration(
                color: neo.tickoff,
                borderRadius: BorderRadius.circular(4),
                border: neo.border(1),
              ),
              clipBehavior: Clip.antiAlias,
              alignment: Alignment.centerLeft,
              child: FractionallySizedBox(
                widthFactor: progress.clamp(0.0, 1.0),
                child: Container(color: neo.ink),
              ),
            ),
          ),
        ),
      );
    });
  }
}
