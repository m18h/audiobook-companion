import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/design_system/neo_tokens.dart';
import '../../../core/utils/mock_flags.dart';
import '../../../core/design_system/widgets/halftone.dart';
import '../../../core/utils/formats.dart';
import '../../entities/application/companion_providers.dart';
import '../../library/application/library_providers.dart';
import '../application/player_controller.dart';

class MiniPlayer extends ConsumerWidget {
  const MiniPlayer({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // No real streaming yet — the now-playing surface is demo-only.
    if (!playbackEnabled) return const SizedBox.shrink();
    final neo = context.neo;
    final player = ref.watch(playerControllerProvider);
    final bookId = player.bookId;
    if (bookId == null) return const SizedBox.shrink();
    final book = ref.watch(bookByIdProvider(bookId)).value;
    final chapter = ref.watch(chapterAtPositionProvider(bookId));
    if (book == null) return const SizedBox.shrink();

    return GestureDetector(
      onTap: () => context.push('/player'),
      child: Container(
        height: 64,
        padding: const EdgeInsets.symmetric(horizontal: 10),
        decoration: BoxDecoration(
          color: neo.card,
          borderRadius: BorderRadius.circular(14),
          border: neo.border(),
          boxShadow: neo.shadow(3),
        ),
        child: Row(
          children: [
            SizedBox(
              width: 44,
              height: 44,
              child: HalftonePanel(
                pitch: 8,
                borderRadius: 8,
                label: null,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    chapter?.title ?? book.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: neo.display(14, weight: FontWeight.w600),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '${chTag(chapter?.idx ?? 0)} · ${fmtHms(player.positionMs)}',
                    style: neo.mono(10),
                  ),
                ],
              ),
            ),
            GestureDetector(
              onTap: () =>
                  ref.read(playerControllerProvider.notifier).toggle(),
              behavior: HitTestBehavior.opaque,
              child: Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: neo.accent,
                  borderRadius: BorderRadius.circular(10),
                  border: neo.border(),
                  boxShadow: neo.shadowDown(),
                ),
                alignment: Alignment.center,
                child: Icon(
                  player.playing ? Icons.pause : Icons.play_arrow,
                  color: neo.inv,
                  size: 24,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
