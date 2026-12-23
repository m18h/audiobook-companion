import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/design_system/neo_tokens.dart';
import '../../../core/design_system/widgets/halftone.dart';
import '../../../core/design_system/widgets/neo_widgets.dart';
import '../../../core/utils/formats.dart';
import '../../entities/application/companion_providers.dart';
import '../../library/application/library_providers.dart';
import '../../library/domain/book.dart';
import '../../settings/application/settings_controller.dart';
import '../../transcription/application/transcript_providers.dart';
import '../application/player_controller.dart';
import '../domain/player_state.dart';

class PlayerScreen extends ConsumerStatefulWidget {
  const PlayerScreen({super.key});

  @override
  ConsumerState<PlayerScreen> createState() => _PlayerScreenState();
}

class _PlayerScreenState extends ConsumerState<PlayerScreen> {
  bool _artFull = false;

  @override
  Widget build(BuildContext context) {
    final neo = context.neo;
    final player = ref.watch(playerControllerProvider);
    final bookId = player.bookId;
    if (bookId == null) {
      return Scaffold(body: Center(child: Text('Nothing playing', style: neo.body(15))));
    }
    final book = ref.watch(bookByIdProvider(bookId)).value;
    final chapter = ref.watch(chapterAtPositionProvider(bookId));
    if (book == null) return const Scaffold(body: SizedBox.shrink());

    final wide = MediaQuery.sizeOf(context).width >= 900;
    return Scaffold(
      backgroundColor: neo.bg,
      body: Stack(
        children: [
          _SwipeDownToClose(
            onClose: () => closePlayer(context),
            child: SafeArea(
              child: wide
                  ? _WideBody(book: book, chapter: chapter,
                      onExpandArt: () => setState(() => _artFull = true))
                  : _PhoneBody(book: book, chapter: chapter,
                      onExpandArt: () => setState(() => _artFull = true)),
            ),
          ),
          if (_artFull)
            _FullscreenArt(
              bookId: bookId,
              chapter: chapter,
              onClose: () => setState(() => _artFull = false),
            ),
        ],
      ),
    );
  }
}

/// Close the player, falling back to the library when the player is the
/// root route (e.g. deep links / MOCK_START=/player).
void closePlayer(BuildContext context) {
  if (context.canPop()) {
    context.pop();
  } else {
    context.go('/library');
  }
}

/// Interactive swipe-down-to-dismiss: the screen follows the finger, pops
/// past a distance/velocity threshold, and snaps back otherwise.
class _SwipeDownToClose extends StatefulWidget {
  const _SwipeDownToClose({required this.child, required this.onClose});

  final Widget child;
  final VoidCallback onClose;

  @override
  State<_SwipeDownToClose> createState() => _SwipeDownToCloseState();
}

class _SwipeDownToCloseState extends State<_SwipeDownToClose>
    with SingleTickerProviderStateMixin {
  late final AnimationController _snap = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 180),
  );
  double _offset = 0;
  bool _closing = false;

  @override
  void dispose() {
    _snap.dispose();
    super.dispose();
  }

  void _onDragStart(DragStartDetails _) => _snap.stop();

  void _onDragUpdate(DragUpdateDetails d) {
    setState(() => _offset = (_offset + d.delta.dy).clamp(0.0, double.infinity));
  }

  void _onDragEnd(DragEndDetails d) {
    if (_closing) return;
    final height = context.size?.height ?? 800;
    final velocity = d.primaryVelocity ?? 0;
    if (_offset > height * 0.18 || velocity > 700) {
      _closing = true;
      widget.onClose();
      return;
    }
    // Snap back.
    if (MediaQuery.of(context).disableAnimations) {
      setState(() => _offset = 0);
      return;
    }
    final tween = Tween<double>(begin: _offset, end: 0)
        .chain(CurveTween(curve: Curves.easeOutCubic))
        .animate(_snap);
    void tick() => setState(() => _offset = tween.value);
    tween.addListener(tick);
    _snap.forward(from: 0).whenCompleteOrCancel(() => tween.removeListener(tick));
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onVerticalDragStart: _onDragStart,
      onVerticalDragUpdate: _onDragUpdate,
      onVerticalDragEnd: _onDragEnd,
      child: Transform.translate(
        offset: Offset(0, _offset),
        child: widget.child,
      ),
    );
  }
}

// --- Phone layout -------------------------------------------------------------

class _PhoneBody extends ConsumerWidget {
  const _PhoneBody({required this.book, required this.chapter, required this.onExpandArt});

  final Book book;
  final Chapter? chapter;
  final VoidCallback onExpandArt;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final neo = context.neo;
    final player = ref.watch(playerControllerProvider);
    return Column(
      children: [
        // Grabber + art hero
        Expanded(
          child: Stack(
            fit: StackFit.expand,
            children: [
              GestureDetector(
                onTap: onExpandArt,
                child: HalftonePanel(
                  border: false,
                  borderRadius: 0,
                  pitch: 12,
                  label: chapter == null
                      ? null
                      : 'ch. ${chapter!.idx + 1} art · tap to expand',
                ),
              ),
              // Scrim fading art into controls
              Positioned.fill(
                child: IgnorePointer(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [Colors.transparent, neo.bg],
                        stops: const [0.55, 0.95],
                      ),
                    ),
                  ),
                ),
              ),
              Positioned(
                top: 8,
                left: 0,
                right: 0,
                child: Center(
                  child: GestureDetector(
                    onTap: () => closePlayer(context),
                    behavior: HitTestBehavior.opaque,
                    child: Container(
                      width: 48,
                      height: 20,
                      alignment: Alignment.center,
                      child: Container(
                        width: 44,
                        height: 5,
                        decoration: BoxDecoration(
                          color: neo.ink,
                          borderRadius: BorderRadius.circular(3),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              if (player.transcriptVisible)
                Positioned(
                  left: 16,
                  right: 16,
                  top: 48,
                  child: _LiveTranscript(bookId: book.id, lines: 5),
                ),
              Positioned(
                left: 16,
                bottom: 8,
                child: _InSceneRow(bookId: book.id),
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 16),
          child: Column(
            children: [
              _NowPlayingHeader(book: book, chapter: chapter),
              const SizedBox(height: 14),
              _ProgressBlock(book: book, chapter: chapter),
              const SizedBox(height: 16),
              _TransportRow(size: 64),
              const SizedBox(height: 14),
              _VolumeSlider(),
              const SizedBox(height: 12),
              _UtilityRow(bookId: book.id),
            ],
          ),
        ),
      ],
    );
  }
}

// --- Wide layout ----------------------------------------------------------------

class _WideBody extends ConsumerWidget {
  const _WideBody({required this.book, required this.chapter, required this.onExpandArt});

  final Book book;
  final Chapter? chapter;
  final VoidCallback onExpandArt;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final neo = context.neo;
    return Padding(
      padding: const EdgeInsets.all(32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          GestureDetector(
            onTap: () => closePlayer(context),
            child: Row(mainAxisSize: MainAxisSize.min, children: [
              Icon(Icons.expand_more, color: neo.ink),
              const SizedBox(width: 6),
              Text('Back', style: neo.display(14, weight: FontWeight.w500)),
            ]),
          ),
          const SizedBox(height: 16),
          Expanded(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: GestureDetector(
                          onTap: onExpandArt,
                          child: HalftonePanel(
                            pitch: 12,
                            tilt: -0.6,
                            label: chapter == null
                                ? null
                                : 'ch. ${chapter!.idx + 1} art · click to expand',
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      _NowPlayingHeader(book: book, chapter: chapter),
                      const SizedBox(height: 14),
                      _ProgressBlock(book: book, chapter: chapter),
                      const SizedBox(height: 16),
                      _TransportRow(size: 56),
                      const SizedBox(height: 12),
                      _VolumeSlider(),
                      const SizedBox(height: 10),
                      _UtilityRow(bookId: book.id),
                    ],
                  ),
                ),
                const SizedBox(width: 32),
                SizedBox(
                  width: 380,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('IN SCENE', style: neo.mono(10)),
                      const SizedBox(height: 10),
                      _InSceneRow(bookId: book.id, withNames: true),
                      const SizedBox(height: 24),
                      Text('LIVE TRANSCRIPT', style: neo.mono(10)),
                      const SizedBox(height: 10),
                      Expanded(
                        child: SingleChildScrollView(
                          child: _LiveTranscript(bookId: book.id, lines: 8),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text('Tap a line to jump there.',
                          style: neo.body(11, color: neo.muted)),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// --- Shared pieces --------------------------------------------------------------

class _NowPlayingHeader extends ConsumerWidget {
  const _NowPlayingHeader({required this.book, required this.chapter});

  final Book book;
  final Chapter? chapter;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final neo = context.neo;
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(chapter?.title ?? book.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: neo.display(20, weight: FontWeight.w600)),
              const SizedBox(height: 2),
              Text(book.title, style: neo.body(13, color: neo.muted)),
            ],
          ),
        ),
        if (chapter != null)
          _SmallRound(
            label: '✦',
            semantics: 'Open chapter page',
            onTap: () => context
                .push('/library/book/${book.id}/chapter/${chapter!.idx}'),
          ),
        const SizedBox(width: 8),
        _SmallRound(
          label: '⋯',
          semantics: 'Open book detail',
          onTap: () => context.push('/library/book/${book.id}'),
        ),
      ],
    );
  }
}

class _SmallRound extends StatelessWidget {
  const _SmallRound(
      {required this.label, required this.onTap, required this.semantics});

  final String label;
  final VoidCallback onTap;
  final String semantics;

  @override
  Widget build(BuildContext context) {
    final neo = context.neo;
    return Semantics(
      button: true,
      label: semantics,
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            color: neo.card,
            shape: BoxShape.circle,
            border: neo.border(),
            boxShadow: neo.shadowDown(),
          ),
          alignment: Alignment.center,
          child: Text(label, style: neo.display(15)),
        ),
      ),
    );
  }
}

class _ProgressBlock extends ConsumerWidget {
  const _ProgressBlock({required this.book, required this.chapter});

  final Book book;
  final Chapter? chapter;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final neo = context.neo;
    final player = ref.watch(playerControllerProvider);
    final chapters = ref.watch(chaptersOfProvider(book.id)).value ?? const [];
    final controller = ref.read(playerControllerProvider.notifier);
    final duration = book.durationMs;
    return Column(
      children: [
        // Display-only: the bar shows position; seeking happens through the
        // skip and chapter controls (and the spoiler line on book detail).
        SizedBox(
          height: 22,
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
                widthFactor: duration == 0
                    ? 0
                    : (player.positionMs / duration).clamp(0.0, 1.0),
                child: Container(color: neo.ink),
              ),
            ),
          ),
        ),
        const SizedBox(height: 6),
        Row(
          children: [
            Text(fmtHms(player.positionMs), style: neo.mono(11)),
            const Spacer(),
            GestureDetector(
              onTap: controller.previousChapter,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 6),
                child: Icon(Icons.skip_previous, size: 18, color: neo.muted),
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
              decoration: BoxDecoration(
                border: neo.border(1.2),
                borderRadius: BorderRadius.circular(6),
              ),
              child: Text(
                '${chTag(chapter?.idx ?? 0)} / ${chapters.length}',
                style: neo.mono(11, color: neo.ink),
              ),
            ),
            GestureDetector(
              onTap: controller.nextChapter,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 6),
                child: Icon(Icons.skip_next, size: 18, color: neo.muted),
              ),
            ),
            const Spacer(),
            Text('-${fmtHms(duration - player.positionMs)}',
                style: neo.mono(11)),
          ],
        ),
      ],
    );
  }
}

class _TransportRow extends ConsumerWidget {
  const _TransportRow({required this.size});

  final double size;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final neo = context.neo;
    final player = ref.watch(playerControllerProvider);
    final skip =
        ref.watch(settingsControllerProvider.select((s) => s.skipSeconds));
    final controller = ref.read(playerControllerProvider.notifier);
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        _BigRound(label: '−$skip', size: size, onTap: () => controller.skip(false)),
        const SizedBox(width: 22),
        GestureDetector(
          onTap: controller.toggle,
          child: Container(
            width: size + 8,
            height: size,
            decoration: BoxDecoration(
              color: neo.accent,
              borderRadius: BorderRadius.circular(16),
              border: neo.border(),
              boxShadow: neo.shadowDown(3),
            ),
            child: Icon(player.playing ? Icons.pause : Icons.play_arrow,
                color: neo.inv, size: size * 0.5),
          ),
        ),
        const SizedBox(width: 22),
        _BigRound(label: '+$skip', size: size, onTap: () => controller.skip(true)),
      ],
    );
  }
}

class _BigRound extends StatelessWidget {
  const _BigRound({required this.label, required this.onTap, required this.size});

  final String label;
  final VoidCallback onTap;
  final double size;

  @override
  Widget build(BuildContext context) {
    final neo = context.neo;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: neo.card,
          shape: BoxShape.circle,
          border: neo.border(),
          boxShadow: neo.shadowDown(),
        ),
        alignment: Alignment.center,
        child: Text(label, style: neo.display(16, weight: FontWeight.w600)),
      ),
    );
  }
}

class _VolumeSlider extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final neo = context.neo;
    final volume =
        ref.watch(playerControllerProvider.select((s) => s.volume));
    final controller = ref.read(playerControllerProvider.notifier);
    return Row(
      children: [
        Icon(Icons.volume_down_outlined, size: 18, color: neo.muted),
        const SizedBox(width: 10),
        Expanded(
          child: LayoutBuilder(builder: (context, c) {
            void handle(Offset local) =>
                controller.setVolume(local.dx / c.maxWidth);
            return GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTapDown: (d) => handle(d.localPosition),
              onHorizontalDragUpdate: (d) => handle(d.localPosition),
              child: SizedBox(
                height: 20,
                child: Center(
                  child: Container(
                    height: 6,
                    decoration: BoxDecoration(
                      color: neo.tickoff,
                      borderRadius: BorderRadius.circular(3),
                      border: neo.border(1),
                    ),
                    clipBehavior: Clip.antiAlias,
                    alignment: Alignment.centerLeft,
                    child: FractionallySizedBox(
                      widthFactor: volume,
                      child: Container(color: neo.ink),
                    ),
                  ),
                ),
              ),
            );
          }),
        ),
        const SizedBox(width: 10),
        Icon(Icons.volume_up_outlined, size: 18, color: neo.muted),
      ],
    );
  }
}

class _UtilityRow extends ConsumerWidget {
  const _UtilityRow({required this.bookId});

  final String bookId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final player = ref.watch(playerControllerProvider);
    final controller = ref.read(playerControllerProvider.notifier);
    final sleepLabel = switch (player.sleepTimer) {
      SleepTimerOff() => null,
      SleepTimerMinutes(:final remainingMs) => fmtShort(remainingMs),
      SleepTimerEndOfChapter() => 'ch. end',
    };
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        _UtilityButton(
          label: '❝',
          active: player.transcriptVisible,
          semantics: 'Toggle live transcript',
          onTap: controller.toggleTranscript,
        ),
        _UtilityButton(
          label: _speedLabel(player.speed),
          semantics: 'Cycle playback speed',
          onTap: controller.cycleSpeed,
        ),
        _UtilityButton(
          label: sleepLabel ?? '☾',
          active: sleepLabel != null,
          semantics: 'Sleep timer',
          onTap: () => _showSleepSheet(context, ref),
        ),
        _UtilityButton(
          label: '☰',
          semantics: 'Open chapter list',
          onTap: () => context.push('/library/book/$bookId?tab=chapters'),
        ),
      ],
    );
  }

  String _speedLabel(double s) =>
      s == s.roundToDouble() ? '${s.round()}×' : '$s×';

  void _showSleepSheet(BuildContext context, WidgetRef ref) {
    final neo = context.neo;
    final controller = ref.read(playerControllerProvider.notifier);
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: neo.card,
      shape: RoundedRectangleBorder(
        borderRadius: const BorderRadius.vertical(top: Radius.circular(18)),
        side: BorderSide(color: neo.ink, width: 1.5),
      ),
      builder: (sheetContext) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Sleep timer', style: neo.display(18, weight: FontWeight.w600)),
              const SizedBox(height: 14),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final m in [5, 10, 15, 30, 45, 60])
                    NeoChip(
                      label: '$m min',
                      onTap: () {
                        controller.setSleepMinutes(m);
                        Navigator.pop(sheetContext);
                      },
                    ),
                  NeoChip(
                    label: 'End of chapter',
                    onTap: () {
                      controller.setSleepEndOfChapter();
                      Navigator.pop(sheetContext);
                    },
                  ),
                  NeoChip(
                    label: 'Off',
                    onTap: () {
                      controller.cancelSleepTimer();
                      Navigator.pop(sheetContext);
                    },
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _UtilityButton extends StatelessWidget {
  const _UtilityButton({
    required this.label,
    required this.onTap,
    required this.semantics,
    this.active = false,
  });

  final String label;
  final VoidCallback onTap;
  final String semantics;
  final bool active;

  @override
  Widget build(BuildContext context) {
    final neo = context.neo;
    return Semantics(
      button: true,
      label: semantics,
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 9),
          decoration: BoxDecoration(
            color: active ? neo.ink : neo.card,
            borderRadius: BorderRadius.circular(10),
            border: neo.border(1.2),
            boxShadow: neo.shadowDown(),
          ),
          child: Text(label,
              style: neo.display(14,
                  weight: FontWeight.w600,
                  color: active ? neo.bg : neo.ink)),
        ),
      ),
    );
  }
}

class _InSceneRow extends ConsumerWidget {
  const _InSceneRow({required this.bookId, this.withNames = false});

  final String bookId;
  final bool withNames;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final neo = context.neo;
    final cast = ref.watch(inSceneProvider(bookId)).take(5).toList();
    if (cast.isEmpty) return const SizedBox.shrink();
    if (withNames) {
      return Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          for (final u in cast)
            GestureDetector(
              onTap: () => context
                  .push('/library/book/$bookId/character/${u.entity.id}'),
              child: Container(
                padding: const EdgeInsets.fromLTRB(4, 4, 12, 4),
                decoration: BoxDecoration(
                  color: neo.card,
                  borderRadius: BorderRadius.circular(20),
                  border: neo.border(1.2),
                ),
                child: Row(mainAxisSize: MainAxisSize.min, children: [
                  CharacterAvatar(initials: initialsOf(u.entity.name), size: 28),
                  const SizedBox(width: 8),
                  Text(u.entity.name,
                      style: neo.display(13, weight: FontWeight.w500)),
                ]),
              ),
            ),
        ],
      );
    }
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text('IN SCENE', style: neo.mono(9)),
        const SizedBox(width: 10),
        SizedBox(
          height: 32,
          width: 32.0 + (cast.length - 1) * 20.0,
          child: Stack(
            children: [
              for (var i = 0; i < cast.length; i++)
                Positioned(
                  left: i * 20.0,
                  child: CharacterAvatar(
                    initials: initialsOf(cast[i].entity.name),
                    onTap: () => context.push(
                        '/library/book/$bookId/character/${cast[i].entity.id}'),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

class _LiveTranscript extends ConsumerWidget {
  const _LiveTranscript({required this.bookId, required this.lines});

  final String bookId;
  final int lines;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final neo = context.neo;
    final position =
        ref.watch(playerControllerProvider.select((s) => s.positionMs));
    final repo = ref.watch(transcriptRepositoryProvider);
    final before = lines >= 8 ? 2 : 1;
    final segments =
        repo.around(bookId, position, before: before, after: lines - before - 1);
    final controller = ref.read(playerControllerProvider.notifier);
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: neo.card,
        borderRadius: BorderRadius.circular(12),
        border: neo.border(),
        boxShadow: neo.shadow(),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (final seg in segments)
            Builder(builder: (context) {
              final isCurrent =
                  position >= seg.startMs && position < seg.endMs;
              final isPast = seg.endMs <= position;
              return GestureDetector(
                onTap: () => controller.seekTo(seg.startMs),
                behavior: HitTestBehavior.opaque,
                child: Container(
                  width: double.infinity,
                  margin: const EdgeInsets.symmetric(vertical: 2),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
                  decoration: BoxDecoration(
                    color: isCurrent ? neo.ink : Colors.transparent,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Opacity(
                    opacity: isCurrent ? 1 : (isPast ? 0.45 : 0.7),
                    child: Text(
                      seg.text,
                      style: neo.body(13,
                          weight:
                              isCurrent ? FontWeight.w600 : FontWeight.w400,
                          color: isCurrent ? neo.bg : neo.ink),
                    ),
                  ),
                ),
              );
            }),
        ],
      ),
    );
  }
}

class _FullscreenArt extends ConsumerWidget {
  const _FullscreenArt(
      {required this.bookId, required this.chapter, required this.onClose});

  final String bookId;
  final Chapter? chapter;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final neo = context.neo;
    final position =
        ref.watch(playerControllerProvider.select((s) => s.positionMs));
    final line = ref.watch(transcriptRepositoryProvider).at(bookId, position);
    return Positioned.fill(
      child: GestureDetector(
        onTap: onClose,
        child: HalftonePanel(
          border: false,
          borderRadius: 0,
          pitch: 14,
          child: SafeArea(
            child: Column(
              children: [
                const SizedBox(height: 14),
                if (chapter != null)
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: neo.card,
                      borderRadius: BorderRadius.circular(16),
                      border: neo.border(1.2),
                    ),
                    child: Text(
                        'Ch. ${chapter!.idx + 1} · ${chapter!.title}',
                        style: neo.mono(11, color: neo.ink)),
                  ),
                const SizedBox(height: 8),
                Text('full-screen chapter art · tap to close',
                    style: neo.mono(9)),
                const Spacer(),
                if (line != null)
                  Container(
                    margin: const EdgeInsets.all(16),
                    padding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 12),
                    decoration: BoxDecoration(
                      color: const Color(0xB80A090E),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(line.text,
                        textAlign: TextAlign.center,
                        style: neo.body(14, color: const Color(0xFFF2EFE9))),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
