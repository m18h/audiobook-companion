import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/toast.dart';
import '../../../core/design_system/neo_tokens.dart';
import '../../../core/design_system/widgets/fullscreen_art.dart';
import '../../../core/design_system/widgets/neo_widgets.dart';
import '../../../core/design_system/widgets/waveform_scrubber.dart';
import '../../../core/utils/formats.dart';
import '../../../core/utils/mock_flags.dart';
import '../../ai/image_prompts.dart';
import '../../ai/presentation/companion_art.dart';
import '../../entities/application/companion_providers.dart';
import '../../entities/domain/story_entity.dart';
import '../../library/application/library_providers.dart';
import '../../library/domain/book.dart';
import '../../library/presentation/widgets/cover_art.dart';
import '../../pipeline/application/pipeline_controller.dart';
import '../../pipeline/application/pipeline_providers.dart';
import '../../../core/diorama/diorama_api.dart' show DioramaUnreachable;
import '../../pipeline/application/pipeline_service.dart';
import '../../player/application/player_controller.dart';
import '../../player/application/progress_controller.dart';
import '../../settings/application/settings_controller.dart';

enum DetailTab { characters, chapters, places }

class BookDetailScreen extends ConsumerStatefulWidget {
  const BookDetailScreen({super.key, required this.bookId, this.initialTab});

  final String bookId;
  final String? initialTab;

  @override
  ConsumerState<BookDetailScreen> createState() => _BookDetailScreenState();
}

class _BookDetailScreenState extends ConsumerState<BookDetailScreen> {
  late DetailTab _tab = switch (widget.initialTab) {
    'chapters' => DetailTab.chapters,
    'places' => DetailTab.places,
    _ => DetailTab.characters,
  };

  void _showCover(Book book) {
    // Ask the server for a sharper render than the 400px list thumbnail.
    final fullUrl = book.coverUrl?.replaceFirst('width=400', 'width=1200');
    showFullscreenArt(
      context,
      title: book.title,
      // Correct aspect ratio, nothing cropped, zoomable. The 400px list
      // thumbnail is already cached, so it fills the frame instantly while
      // the 1200px render streams in behind it.
      art: CoverArt(
        coverUrl: fullUrl,
        previewUrl: book.coverUrl,
        fit: BoxFit.contain,
        border: false,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final neo = context.neo;
    final bookAsync = ref.watch(bookByIdProvider(widget.bookId));
    final book = bookAsync.value;
    if (book == null) {
      return Scaffold(
        body: Center(
          child: bookAsync.isLoading
              ? Text('LOADING…', style: neo.mono(10))
              : Text('Book not found', style: neo.body(15)),
        ),
      );
    }
    final progress = ref.watch(bookProgressProvider(widget.bookId));
    final chapters =
        ref.watch(chaptersOfProvider(widget.bookId)).value ?? const [];
    var furthestChapterIdx = 0;
    for (final c in chapters) {
      if (progress.furthestMs >= c.startMs) furthestChapterIdx = c.idx;
    }
    final spoilers = ref.watch(
      settingsControllerProvider.select((s) => s.spoilerProtection),
    );
    final wide = MediaQuery.sizeOf(context).width >= 900;
    final pad = wide ? 32.0 : 16.0;

    return Scaffold(
      body: Stack(
        children: [
          SafeArea(
            child: ListView(
              padding: EdgeInsets.fromLTRB(pad, 12, pad, 140),
              children: [
                GestureDetector(
                  onTap: () => context.pop(),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.chevron_left, color: neo.ink),
                      Text(
                        'Library',
                        style: neo.display(14, weight: FontWeight.w500),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Semantics(
                      button: true,
                      label: 'View cover full screen',
                      child: GestureDetector(
                        onTap: () => _showCover(book),
                        child: SizedBox(
                          width: wide ? 150 : 108,
                          height: wide ? 225 : 162,
                          child: Transform.rotate(
                            angle: -1.2 * 3.14159 / 180,
                            child: CoverArt(coverUrl: book.coverUrl),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 18),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (book.inSeries)
                            Text(
                              '${book.seriesName!.toUpperCase()} · BOOK ${book.seriesNum}',
                              style: neo.mono(9),
                            ),
                          const SizedBox(height: 4),
                          Text(
                            book.title,
                            style: neo.display(
                              wide ? 28 : 21,
                              weight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            book.author,
                            style: neo.body(13, color: neo.muted),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            fmtDuration(book.durationMs),
                            style: neo.mono(10),
                          ),
                          const SizedBox(height: 12),
                          Wrap(
                            spacing: 10,
                            runSpacing: 10,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            children: [
                              _ProcessButton(bookId: widget.bookId),
                              _MarkReadButton(book: book),
                              _PlayButton(
                                // Enabled once playback exists (mock demo
                                // for now; just_audio next).
                                onTap: playbackEnabled
                                    ? () {
                                        ref
                                            .read(
                                              playerControllerProvider.notifier,
                                            )
                                            .loadBook(
                                              widget.bookId,
                                              autoplay: true,
                                            );
                                        context.push('/player');
                                      }
                                    : null,
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 22),
                // Spoiler scrubber
                NeoCard(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 10),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Text('00:00', style: neo.mono(9)),
                          const Spacer(),
                          Text(
                            chapters.isEmpty
                                ? 'YOU · ${fmtHms(progress.furthestMs)}'
                                : 'YOU · ${chTag(furthestChapterIdx)} · ${fmtHms(progress.furthestMs)}',
                            style: neo.mono(9, color: neo.accentText),
                          ),
                          const Spacer(),
                          Text(fmtHms(book.durationMs), style: neo.mono(9)),
                        ],
                      ),
                      const SizedBox(height: 8),
                      WaveformScrubber(
                        barCount: wide ? 96 : 48,
                        progress: book.durationMs == 0
                            ? 0
                            : progress.furthestMs / book.durationMs,
                        // Dragging the line IS simulated listening — with
                        // playback disabled it would only desync furthest
                        // from reality, so the scrubber is display-only.
                        onScrub: !playbackEnabled
                            ? null
                            : (f) {
                                final ms = (f * book.durationMs).round();
                                final controller = ref.read(
                                  playerControllerProvider.notifier,
                                );
                                if (ref
                                        .read(playerControllerProvider)
                                        .bookId !=
                                    widget.bookId) {
                                  controller.loadBook(widget.bookId);
                                }
                                // Forward scrubbing is deliberate
                                // self-spoiling: it advances furthest and
                                // fires unlock toasts.
                                controller.seekTo(ms);
                              },
                      ),
                      const SizedBox(height: 8),
                      Text(
                        !spoilers
                            ? 'Spoiler protection is off — everything is visible.'
                            : playbackEnabled
                                ? 'Drag the line — anything past it stays sealed until you hear it.'
                                : 'Anything past the line stays sealed until you hear it.',
                        style: neo.body(11, color: neo.muted),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                NeoSegmented<DetailTab>(
                  options: DetailTab.values,
                  labelOf: (t) => switch (t) {
                    DetailTab.characters => 'Characters',
                    DetailTab.chapters => 'Chapters',
                    DetailTab.places => 'Places',
                  },
                  selected: _tab,
                  onChanged: (t) => setState(() => _tab = t),
                ),
                const SizedBox(height: 18),
                switch (_tab) {
                  DetailTab.characters => _CharactersTab(
                    bookId: widget.bookId,
                    wide: wide,
                  ),
                  DetailTab.chapters => _ChaptersTab(bookId: widget.bookId),
                  DetailTab.places => _PlacesTab(
                    bookId: widget.bookId,
                    wide: wide,
                  ),
                },
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// The status-aware Process button. In-flight states are disabled and
/// report live progress; finished/failed books can be (re)processed.
class _ProcessButton extends ConsumerWidget {
  const _ProcessButton({required this.bookId});

  final String bookId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final status = ref.watch(companionStatusProvider(bookId));
    // The server stops a running job before wiping the book; the on-device
    // loop can't, so there a book has to finish first.
    final canRestart =
        ref.watch(settingsControllerProvider.select((s) => s.viaDiorama));

    final String processingLabel;
    if (mockSignedIn) {
      final pct = ref.watch(pipelineControllerProvider
          .select((q) => q.current?.progress.floor() ?? 0));
      processingLabel = 'Processing · $pct%';
    } else {
      final jp = ref.watch(bookJobProgressProvider(bookId));
      processingLabel =
          jp.total == 0 ? 'Processing' : 'Processing · ${jp.done}/${jp.total}';
    }

    Future<void> start({required bool re}) async {
      final toasts = ref.read(toastControllerProvider.notifier);
      if (mockSignedIn) {
        toasts.show(re ? 'Re-processing from the top' : 'Added to the queue');
        if (context.mounted) context.go('/queue');
        return;
      }
      final service = ref.read(pipelineServiceProvider);
      if (context.mounted) context.go('/queue');
      try {
        final target = await (re
            ? service.reprocessBook(bookId)
            : service.enqueueBook(bookId));
        toasts.show(switch (target) {
          ProcessTarget.server => re
              ? 'Re-processing on your Diorama server'
              : 'Queued on your Diorama server',
          ProcessTarget.device =>
            re ? 'Re-processing from the top' : 'Added to the queue',
        });
      } on DioramaUnreachable {
        toasts.show('Can’t reach your Diorama server — try again later');
      } catch (e) {
        toasts.show('Couldn’t start processing');
      }
    }

    return NeoButton(
      label: switch (status) {
        CompanionStatus.none => 'Process',
        CompanionStatus.ready => 'Re-Process',
        CompanionStatus.failed => 'Failed · Retry',
        CompanionStatus.queued => 'Queued',
        CompanionStatus.paused => 'Paused',
        CompanionStatus.processing => processingLabel,
      },
      style: status == CompanionStatus.none
          ? NeoButtonStyle.filled
          : NeoButtonStyle.outline,
      onTap: switch (status) {
        CompanionStatus.none => () => start(re: false),
        // Failed = only the failed steps run again; a finished book asks
        // what to redo.
        CompanionStatus.failed => () => start(re: false),
        CompanionStatus.ready => () async {
            final choice = await _showReprocessSheet(context);
            switch (choice) {
              case _ReprocessChoice.transcript:
                await start(re: true);
              case _ReprocessChoice.images:
                ref
                    .read(toastControllerProvider.notifier)
                    .show('Redrawing the art');
                if (context.mounted) context.go('/queue');
                if (!mockSignedIn) {
                  try {
                    await ref
                        .read(pipelineServiceProvider)
                        .reprocessImages(bookId);
                  } catch (_) {
                    ref
                        .read(toastControllerProvider.notifier)
                        .show('Couldn’t start redrawing');
                  }
                }
              case null:
                break;
            }
          },
        CompanionStatus.queued ||
        CompanionStatus.paused ||
        CompanionStatus.processing =>
          canRestart
              ? () async {
                  if (await _confirmRestart(context)) await start(re: true);
                }
              : null,
      },
    );
  }
}

/// Restarting mid-run throws away finished work, so ask first.
Future<bool> _confirmRestart(BuildContext context) async {
  final neo = context.neo;
  final restart = await showModalBottomSheet<bool>(
    context: context,
    backgroundColor: neo.card,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
    ),
    builder: (sheet) => SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 18, 20, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Start this book over?',
                style: neo.display(18, weight: FontWeight.w600)),
            const SizedBox(height: 4),
            Text('Stops the current run and discards what it has made so far.',
                style: neo.body(12, color: neo.muted)),
            const SizedBox(height: 16),
            NeoButton(
              label: 'Start over',
              onTap: () => Navigator.of(sheet).pop(true),
            ),
            const SizedBox(height: 10),
            NeoButton(
              label: 'Keep going',
              style: NeoButtonStyle.outline,
              onTap: () => Navigator.of(sheet).pop(false),
            ),
          ],
        ),
      ),
    ),
  );
  return restart ?? false;
}

enum _ReprocessChoice { transcript, images }

/// What should a Re-Process redo? Transcript re-runs the whole pipeline
/// (transcription + characters & places); images regenerate art alone —
/// parked until image generation ships.
Future<_ReprocessChoice?> _showReprocessSheet(BuildContext context) {
  final neo = context.neo;
  return showModalBottomSheet<_ReprocessChoice>(
    context: context,
    backgroundColor: neo.card,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
    ),
    builder: (sheet) => SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 18, 20, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Re-process what?',
                style: neo.display(18, weight: FontWeight.w600)),
            const SizedBox(height: 4),
            Text('Transcript starts the book over from scratch. Images '
                'redraws the art and keeps everything else.',
                style: neo.body(12, color: neo.muted)),
            const SizedBox(height: 16),
            NeoButton(
              label: 'Transcript & companions',
              onTap: () =>
                  Navigator.of(sheet).pop(_ReprocessChoice.transcript),
            ),
            const SizedBox(height: 10),
            NeoButton(
              label: 'Images only',
              style: NeoButtonStyle.outline,
              onTap: () => Navigator.of(sheet).pop(_ReprocessChoice.images),
            ),
          ],
        ),
      ),
    ),
  );
}

/// Square play button (mini-player style, card background). Disabled until
/// playback exists.
/// Toggle finished/unread. Finished = the same "under a minute left" rule
/// the Continue carousel uses. Marking read unlocks everything; marking
/// unread resets progress AND re-seals spoilers.
class _MarkReadButton extends ConsumerWidget {
  const _MarkReadButton({required this.book});

  final Book book;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final neo = context.neo;
    final progress = ref.watch(bookProgressProvider(book.id));
    final finished = book.durationMs > 0 &&
        book.durationMs - progress.currentMs < 60000;
    return Semantics(
      button: true,
      label: finished ? 'Mark as unread' : 'Mark as finished',
      child: GestureDetector(
        onTap: () {
          final progressCtl = ref.read(progressControllerProvider.notifier);
          final toasts = ref.read(toastControllerProvider.notifier);
          if (finished) {
            progressCtl.reset(book.id);
            toasts.show('Marked unread — spoilers resealed');
          } else {
            progressCtl.markFinished(book.id, book.durationMs);
            toasts.show('Marked finished — everything unlocked');
          }
        },
        child: Container(
          width: 50,
          height: 46,
          decoration: BoxDecoration(
            color: finished ? neo.accent : neo.card,
            borderRadius: BorderRadius.circular(12),
            border: neo.border(),
            boxShadow: neo.shadowDown(3),
          ),
          child: Icon(Icons.check,
              color: finished ? Colors.white : neo.ink, size: 24),
        ),
      ),
    );
  }
}

class _PlayButton extends StatelessWidget {
  const _PlayButton({required this.onTap});

  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final neo = context.neo;
    return Semantics(
      button: true,
      label: 'Play',
      child: Opacity(
        opacity: onTap == null ? 0.45 : 1,
        child: GestureDetector(
          onTap: onTap,
          child: Container(
            width: 50,
            height: 46,
            decoration: BoxDecoration(
              color: neo.card,
              borderRadius: BorderRadius.circular(12),
              border: neo.border(),
              boxShadow: neo.shadowDown(3),
            ),
            child: Icon(Icons.play_arrow, color: neo.ink, size: 24),
          ),
        ),
      ),
    );
  }
}

class _CharactersTab extends ConsumerWidget {
  const _CharactersTab({required this.bookId, required this.wide});

  final String bookId;
  final bool wide;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final neo = context.neo;
    final gated = ref.watch(
      gatedEntitiesProvider(bookId, EntityKind.character),
    );
    if (gated.isEmpty) {
      return Text(
        'No characters yet — processing will find them.',
        style: neo.body(13, color: neo.muted),
      );
    }
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: SliverGridDelegateWithMaxCrossAxisExtent(
        maxCrossAxisExtent: wide ? 220 : 180,
        mainAxisSpacing: 16,
        crossAxisSpacing: 14,
        childAspectRatio: 0.78,
      ),
      itemCount: gated.length,
      itemBuilder: (context, i) {
        final g = gated[i];
        return switch (g) {
          UnlockedEntity(:final entity) => GestureDetector(
            onTap: () =>
                context.push('/library/book/$bookId/character/${entity.id}'),
            child: Stack(
              children: [
                Positioned.fill(
                  child: CompanionArt(
                    bookId: bookId,
                    kind: ImageKind.portrait.name,
                    targetId: entity.id,
                    label: 'character art',
                  ),
                ),
                Positioned(
                  left: 8,
                  right: 8,
                  bottom: 8,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: neo.card,
                      borderRadius: BorderRadius.circular(8),
                      border: neo.border(1.2),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          entity.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: neo.display(13, weight: FontWeight.w600),
                        ),
                        Text(
                          entity.role,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: neo.body(10, color: neo.muted),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          SealedEntity(:final firstChapterIdx) => Semantics(
            label:
                'Locked character — keep listening, you meet them in chapter ${firstChapterIdx + 1}',
            child: NeoSealedCard(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text('?', style: neo.display(34, color: neo.dash)),
                  const SizedBox(height: 6),
                  Text(
                    'Meet in Ch. ${firstChapterIdx + 1}',
                    style: neo.mono(10, color: neo.dash),
                  ),
                ],
              ),
            ),
          ),
        };
      },
    );
  }
}

class _ChaptersTab extends ConsumerWidget {
  const _ChaptersTab({required this.bookId});

  final String bookId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final neo = context.neo;
    final gated = ref.watch(gatedChaptersProvider(bookId));
    if (gated.isEmpty) {
      return Text('No chapters yet.', style: neo.body(13, color: neo.muted));
    }
    return Column(
      children: [
        for (final g in gated)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: switch (g) {
              UnlockedChapter(:final chapter, :final badge) => NeoCard(
                padding: const EdgeInsets.all(10),
                onTap: () => context.push(
                  '/library/book/$bookId/chapter/${chapter.idx}',
                ),
                child: Row(
                  children: [
                    SizedBox(
                      width: 56,
                      height: 56,
                      child: CompanionArt.chapter(bookId, chapter.idx,
                          pitch: 8, borderRadius: 8),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(chTag(chapter.idx), style: neo.mono(9)),
                          const SizedBox(height: 2),
                          Text(
                            chapter.title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: neo.display(14, weight: FontWeight.w600),
                          ),
                        ],
                      ),
                    ),
                    if (badge == ChapterBadge.now)
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: neo.accent,
                          borderRadius: BorderRadius.circular(6),
                          border: neo.border(1.2),
                        ),
                        child: Text('NOW', style: neo.mono(9, color: neo.inv)),
                      )
                    else if (badge == ChapterBadge.finished)
                      Text('✓', style: neo.display(15, color: neo.good)),
                  ],
                ),
              ),
              SealedChapter(:final idx, :final unlocksAtMs) => Semantics(
                label:
                    'Chapter ${idx + 1} locked — unlocks at ${fmtHms(unlocksAtMs)}',
                child: NeoSealedCard(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 14,
                  ),
                  child: Row(
                    children: [
                      Text(chTag(idx), style: neo.mono(9, color: neo.dash)),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          'Unlocks at ${fmtHms(unlocksAtMs)}',
                          style: neo.body(12, color: neo.dash),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            },
          ),
      ],
    );
  }
}

class _PlacesTab extends ConsumerWidget {
  const _PlacesTab({required this.bookId, required this.wide});

  final String bookId;
  final bool wide;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final neo = context.neo;
    final gated = ref.watch(gatedEntitiesProvider(bookId, EntityKind.place));
    if (gated.isEmpty) {
      return Text('No places yet.', style: neo.body(13, color: neo.muted));
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final g in gated)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: switch (g) {
              UnlockedEntity(:final entity) => GestureDetector(
                onTap: () => showFullscreenArt(
                  context,
                  title: entity.name,
                  art: CompanionArt(
                      bookId: bookId,
                      kind: ImageKind.placeArt.name,
                      targetId: entity.id,
                      label: 'place art',
                      fit: BoxFit.contain,
                      border: false),
                  aspectRatio: 3 / 2,
                ),
                child: SizedBox(
                  height: wide ? 150 : 120,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      CompanionArt(
                        bookId: bookId,
                        kind: ImageKind.placeArt.name,
                        targetId: entity.id,
                        label: 'place art',
                      ),
                      Positioned(
                        left: 10,
                        bottom: 10,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 9,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: neo.card,
                            borderRadius: BorderRadius.circular(8),
                            border: neo.border(1.2),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                entity.name,
                                style: neo.display(13, weight: FontWeight.w600),
                              ),
                              Text(
                                'First seen Ch. ${entity.firstChapterIdx + 1}',
                                style: neo.mono(9),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              SealedEntity(:final firstChapterIdx) => Semantics(
                label:
                    'Locked place — you reach it in chapter ${firstChapterIdx + 1}',
                child: NeoSealedCard(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 20,
                  ),
                  child: Center(
                    child: Text(
                      'A place you’ll reach in Ch. ${firstChapterIdx + 1}',
                      style: neo.body(12, color: neo.dash),
                    ),
                  ),
                ),
              ),
            },
          ),
      ],
    );
  }
}
