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
import '../application/companion_providers.dart';

class CharacterScreen extends ConsumerWidget {
  const CharacterScreen(
      {super.key, required this.bookId, required this.entityId});

  final String bookId;
  final String entityId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final neo = context.neo;
    final detail = ref.watch(entityDetailProvider(bookId, entityId));
    // Null means sealed (or unknown) — the gate holds on deep links too.
    if (detail == null) {
      return Scaffold(
        body: SafeArea(
          child: Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text('?', style: neo.display(44, color: neo.dash)),
                  const SizedBox(height: 10),
                  Text('You haven’t met them yet',
                      style: neo.display(20, weight: FontWeight.w700)),
                  const SizedBox(height: 6),
                  Text('Keep listening — they’ll appear here the moment you do.',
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
    final e = detail.entity;
    final version = detail.visibleVersion;
    final hasPortrait = ref
            .watch(bookArtPathsProvider(bookId))
            .value
            ?.containsKey('${ImageKind.portrait.name}/${e.id}/0') ??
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
            const SizedBox(height: 16),
            Center(
              child: Semantics(
                button: true,
                label: 'View portrait full screen',
                child: GestureDetector(
                  onTap: () => showFullscreenArt(
                    context,
                    title: e.name,
                    art: CompanionArt(
                        bookId: bookId,
                        kind: ImageKind.portrait.name,
                        targetId: e.id,
                        label: 'portrait · ${e.name}',
                        fit: BoxFit.contain,
                        border: false),
                    aspectRatio: hasPortrait ? null : 4 / 5,
                  ),
                  child: SizedBox(
                    width: wide ? 320 : 260,
                    height: wide ? 400 : 325,
                    child: CompanionArt(
                      bookId: bookId,
                      kind: ImageKind.portrait.name,
                      targetId: e.id,
                      tilt: -1,
                      label: 'portrait · ${e.name}',
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 20),
            Text(e.name,
                style: neo.display(wide ? 34 : 26, weight: FontWeight.w700)),
            const SizedBox(height: 4),
            Text(
              '${e.role.isEmpty ? '' : '${e.role} · '}'
              'first heard Ch. ${e.firstChapterIdx + 1}, ${fmtHms(e.firstHeardMs)}',
              style: neo.mono(10),
            ),
            if (version != null) ...[
              const SizedBox(height: 14),
              Text(version.description,
                  style: neo.body(15, height: 1.5)),
              const SizedBox(height: 8),
              Text('AS OF CH. ${version.asOfChapter + 1} — THE STORY MAY CHANGE THEM YET',
                  style: neo.mono(8)),
            ] else if (detail.descriptionSealed) ...[
              const SizedBox(height: 14),
              Text(
                  'Their description unlocks when you finish '
                  'Ch. ${e.firstChapterIdx + 1}.',
                  style: neo.body(14, color: neo.muted, height: 1.45)),
            ],
            const SizedBox(height: 24),
            Text('APPEARS IN', style: neo.mono(10)),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final idx in detail.unlockedChapterIdxs)
                  NeoChip(
                    label: chTag(idx),
                    mono: true,
                    onTap: () =>
                        context.push('/library/book/$bookId/chapter/$idx'),
                  ),
                if (detail.sealedAppearancesRemain)
                  NeoSealedCard(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 12, vertical: 8),
                    borderRadius: 10,
                    child: Text('+ later, sealed',
                        style: neo.mono(10, color: neo.dash)),
                  ),
              ],
            ),
            const SizedBox(height: 26),
            Text('OTHER LOOKS', style: neo.mono(10)),
            const SizedBox(height: 10),
            Row(
              children: [
                for (var i = 0; i < 3; i++) ...[
                  Expanded(
                    child: GestureDetector(
                      onTap: () => showFullscreenArt(
                        context,
                        title: '${e.name} · look ${i + 1}',
                        art: const HalftonePanel(
                            darker: true, label: 'drawing…'),
                        aspectRatio: 3 / 4,
                      ),
                      child: AspectRatio(
                        aspectRatio: 3 / 4,
                        child: HalftonePanel(
                          darker: true,
                          pitch: 8,
                          label: 'drawing…',
                        ),
                      ),
                    ),
                  ),
                  if (i < 2) const SizedBox(width: 10),
                ],
              ],
            ),
            const SizedBox(height: 6),
            Text(
              'Alternate portraits are drawn when your device is charging, or '
              'on demand.',
              style: neo.body(11, color: neo.muted),
            ),
          ],
        ),
      ),
    );
  }
}
