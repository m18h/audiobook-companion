import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/design_system/neo_tokens.dart';
import '../../../core/design_system/widgets/fullscreen_art.dart';
import '../../../core/design_system/widgets/halftone.dart';
import '../../ai/image_prompts.dart';
import '../../ai/presentation/companion_art.dart';
import '../../../core/design_system/widgets/neo_widgets.dart';
import '../../../core/utils/formats.dart';
import '../../../core/utils/mock_flags.dart';
import '../../entities/application/companion_providers.dart';
import '../../pipeline/application/pipeline_providers.dart';
import '../../entities/domain/story_entity.dart';
import '../../player/application/player_controller.dart';
import '../../transcription/application/transcript_providers.dart';

class ChapterScreen extends ConsumerWidget {
  const ChapterScreen(
      {super.key, required this.bookId, required this.chapterIdx});

  final String bookId;
  final int chapterIdx;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final neo = context.neo;
    final gated = ref.watch(gatedChaptersProvider(bookId));
    final match = gated
        .whereType<UnlockedChapter>()
        .where((c) => c.chapter.idx == chapterIdx)
        .toList();
    // Sealed chapters have no page — the gate holds even on deep links.
    if (match.isEmpty) {
      return Scaffold(
        body: SafeArea(
          child: Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text('Sealed', style: neo.display(22, weight: FontWeight.w700)),
                  const SizedBox(height: 8),
                  Text('Keep listening — this chapter unlocks when you reach it.',
                      textAlign: TextAlign.center,
                      style: neo.body(13, color: neo.muted)),
                  const SizedBox(height: 16),
                  NeoButton(label: 'Back', onTap: () => context.pop()),
                ],
              ),
            ),
          ),
        ),
      );
    }
    final chapter = match.first.chapter;
    final cast = ref
        .watch(gatedEntitiesProvider(bookId, EntityKind.character))
        .whereType<UnlockedEntity>()
        .where((u) => u.entity.chapterIdxs.contains(chapterIdx))
        .toList();
    final excerpt = mockSignedIn
        ? [
            for (final s in ref
                .watch(transcriptRepositoryProvider)
                .excerpt(bookId, chapterIdx))
              ExcerptLine(s.startMs, s.text)
          ]
        : ref.watch(chapterExcerptProvider(bookId, chapterIdx)).value ??
            const <ExcerptLine>[];
    final hasArt = ref.watch(bookArtPathsProvider(bookId)).value?.containsKey(
            '${ImageKind.chapterArt.name}/ch$chapterIdx/0') ??
        false;
    final wide = MediaQuery.sizeOf(context).width >= 900;
    final pad = wide ? 32.0 : 16.0;

    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: EdgeInsets.fromLTRB(pad, 12, pad, 140),
          children: [
            GestureDetector(
              onTap: () => context.pop(),
              child: Row(mainAxisSize: MainAxisSize.min, children: [
                Icon(Icons.chevron_left, color: neo.ink),
                Text('Back', style: neo.display(14, weight: FontWeight.w500)),
              ]),
            ),
            const SizedBox(height: 14),
            Semantics(
              button: true,
              label: 'View chapter art full screen',
              child: GestureDetector(
                onTap: () => showFullscreenArt(
                  context,
                  title: 'Ch. ${chapterIdx + 1} · ${chapter.title}',
                  art: CompanionArt.chapter(bookId, chapterIdx,
                      label: 'ch. ${chapterIdx + 1} art',
                      fit: BoxFit.contain,
                      border: false),
                  // Real art letterboxes at its own ratio; the placeholder
                  // has no intrinsic size and still needs the box.
                  aspectRatio: hasArt ? null : 3 / 2,
                ),
                child: SizedBox(
                  height: wide ? 380 : 300,
                  child: CompanionArt.chapter(bookId, chapterIdx,
                      tilt: -0.8, label: 'ch. ${chapterIdx + 1} art'),
                ),
              ),
            ),
            const SizedBox(height: 18),
            Text(
              '${chTag(chapterIdx)} · ${fmtHms(chapter.startMs)} · ${fmtShort(chapter.durationMs)}',
              style: neo.mono(10),
            ),
            const SizedBox(height: 6),
            Text(chapter.title,
                style: neo.display(wide ? 28 : 22, weight: FontWeight.w700)),
            const SizedBox(height: 8),
            Text(
                match.first.summarySealed
                    ? 'The picture and summary unlock when you finish this chapter.'
                    : chapter.summary,
                style: neo.body(14, color: neo.muted, height: 1.45)),
            // Playback UI is demo-only until just_audio lands.
            if (playbackEnabled) ...[
              const SizedBox(height: 16),
              NeoButton(
                label: '▶  Listen from here',
                onTap: () {
                  ref.read(playerControllerProvider.notifier).loadBook(bookId,
                      positionMs: chapter.startMs, autoplay: true);
                  context.push('/player');
                },
              ),
            ],
            if (cast.isNotEmpty) ...[
              const SizedBox(height: 26),
              Text('IN THIS CHAPTER', style: neo.mono(10)),
              const SizedBox(height: 12),
              Wrap(
                spacing: 14,
                runSpacing: 12,
                children: [
                  for (final u in cast)
                    GestureDetector(
                      onTap: () => context.push(
                          '/library/book/$bookId/character/${u.entity.id}'),
                      child: Column(
                        children: [
                          CharacterAvatar(
                              initials: initialsOf(u.entity.name), size: 56),
                          const SizedBox(height: 5),
                          Text(u.entity.name.split(' ').first,
                              style: neo.body(11)),
                        ],
                      ),
                    ),
                ],
              ),
            ],
            if (excerpt.isNotEmpty) ...[
              const SizedBox(height: 26),
              Text('FROM THE TRANSCRIPT', style: neo.mono(10)),
              const SizedBox(height: 10),
              NeoCard(
                padding: const EdgeInsets.all(14),
                child: Column(
                  children: [
                    for (final seg in excerpt)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 5),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            SizedBox(
                              width: 66,
                              child: Text(fmtHms(seg.startMs),
                                  style: neo.mono(9)),
                            ),
                            Expanded(
                              child: Text(seg.text.trim(),
                                  style: neo.body(13, height: 1.4)),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
