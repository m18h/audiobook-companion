import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show HapticFeedback;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/design_system/neo_tokens.dart';
import '../../../core/design_system/widgets/halftone.dart';
import '../../../core/design_system/widgets/neo_widgets.dart';
import '../../../core/utils/formats.dart';
import '../../entities/application/companion_providers.dart';
import '../../../core/utils/mock_flags.dart';
import '../../pipeline/application/pipeline_controller.dart';
import '../../pipeline/application/pipeline_providers.dart';
import '../../player/application/download_controller.dart';
import '../../player/application/player_controller.dart';
import '../../player/application/progress_controller.dart';
import '../../player/data/media_repository.dart';
import '../application/library_providers.dart';
import '../domain/book.dart';
import 'widgets/cover_art.dart';

enum _Filter { illustrated, processing, downloaded, all }

enum _View { all, series }

class LibraryScreen extends ConsumerStatefulWidget {
  const LibraryScreen({super.key});

  @override
  ConsumerState<LibraryScreen> createState() => _LibraryScreenState();
}

class _LibraryScreenState extends ConsumerState<LibraryScreen> {
  _Filter _filter = _Filter.all;
  _View _view = _View.all;
  String _search = '';
  bool _searchOpen = false;
  final _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  /// Filters use the LIVE pipeline status (DB-backed for real books), not
  /// the static Book field.
  List<Book> _filtered(
      List<Book> books, Map<String, CompanionStatus> statusOf) {
    final downloads = ref.watch(downloadsProvider).value ?? const {};
    var out = books.where((b) {
      final status = statusOf[b.id] ?? CompanionStatus.none;
      return switch (_filter) {
        _Filter.illustrated => status == CompanionStatus.ready ||
            status == CompanionStatus.processing,
        _Filter.processing => status != CompanionStatus.none &&
            status != CompanionStatus.ready,
        _Filter.downloaded => downloads[b.id] == kDownloadDone,
        _Filter.all => true,
      };
    });
    if (_search.isNotEmpty) {
      final q = _search.toLowerCase();
      out = out.where((b) =>
          b.title.toLowerCase().contains(q) ||
          b.author.toLowerCase().contains(q));
    }
    return out.toList();
  }

  @override
  Widget build(BuildContext context) {
    final neo = context.neo;
    final booksAsync = ref.watch(allBooksProvider);
    final wide = MediaQuery.sizeOf(context).width >= 900;
    final pad = wide ? 32.0 : 20.0;
    final showContinue = _search.isEmpty && _filter != _Filter.processing &&
        _filter != _Filter.downloaded;

    return Scaffold(
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Header: title · All|Series toggle · search button
            Padding(
              padding: EdgeInsets.fromLTRB(pad, 6, pad, 12),
              child: Row(
                children: [
                  Expanded(
                    child: Text('Library',
                        style: neo.display(27, weight: FontWeight.w500)),
                  ),
                  _ViewToggle(
                    view: _view,
                    onChanged: (v) => setState(() => _view = v),
                  ),
                  const SizedBox(width: 12),
                  _SearchButton(
                    active: _searchOpen,
                    onTap: () => setState(() {
                      _searchOpen = !_searchOpen;
                      if (!_searchOpen) {
                        _search = '';
                        _searchController.clear();
                      }
                    }),
                  ),
                ],
              ),
            ),
            if (_searchOpen)
              Padding(
                padding: EdgeInsets.fromLTRB(pad, 0, pad, 12),
                child: SizedBox(
                  height: 46,
                  child: TextField(
                    controller: _searchController,
                    autofocus: true,
                    onChanged: (v) => setState(() => _search = v),
                    style: neo.body(15),
                    decoration: InputDecoration(
                      hintText: 'Search titles or authors',
                      hintStyle: neo.body(15, color: neo.muted),
                      filled: true,
                      fillColor: neo.card,
                      contentPadding:
                          const EdgeInsets.symmetric(horizontal: 14),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                        borderSide: BorderSide(color: neo.ink, width: 1.5),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                        borderSide: BorderSide(color: neo.accent, width: 2),
                      ),
                    ),
                  ),
                ),
              ),
            // Filter chips
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: EdgeInsets.fromLTRB(pad, 0, pad, 14),
              child: Row(
                children: [
                  for (final f in _Filter.values) ...[
                    _FilterChip(
                      label: switch (f) {
                        _Filter.illustrated => 'Illustrated',
                        _Filter.processing => 'Processing',
                        _Filter.downloaded => 'Downloaded',
                        _Filter.all => 'All',
                      },
                      selected: _filter == f,
                      onTap: () => setState(() => _filter = f),
                    ),
                    if (f != _Filter.all) const SizedBox(width: 8),
                  ],
                ],
              ),
            ),
            Expanded(
              child: RefreshIndicator(
                onRefresh: () =>
                    ref.read(librarySyncProvider.notifier).refresh(),
                child: ListView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: EdgeInsets.fromLTRB(pad, 2, pad, 170),
                  children: [
                  if (showContinue) const _ContinueCarousel(),
                  switch (booksAsync) {
                    AsyncError() => _LoadError(
                        onRetry: () {
                          ref.read(bookRepositoryProvider).invalidate();
                          ref.invalidate(allBooksProvider);
                        },
                      ),
                    AsyncData(:final value) => Builder(builder: (context) {
                        final statusOf = {
                          for (final b in value)
                            b.id: ref.watch(companionStatusProvider(b.id)),
                        };
                        final books = _filtered(value, statusOf);
                        if (books.isEmpty) {
                          return Padding(
                            padding: const EdgeInsets.symmetric(
                                vertical: 30, horizontal: 10),
                            child: Center(
                              child: Text('No books match.',
                                  style: neo.body(14, color: neo.muted)),
                            ),
                          );
                        }
                        return _view == _View.all
                            ? _BookGrid(books: books, wide: wide)
                            : _SeriesGroups(books: books, wide: wide);
                      }),
                    _ => Padding(
                        padding: const EdgeInsets.symmetric(vertical: 40),
                        child: Center(
                            child:
                                Text('LOADING LIBRARY…', style: neo.mono(10))),
                      ),
                  },
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _LoadError extends StatelessWidget {
  const _LoadError({required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final neo = context.neo;
    return NeoCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Couldn’t load your library',
              style: neo.display(16, weight: FontWeight.w600)),
          const SizedBox(height: 6),
          Text('Check the server connection and try again.',
              style: neo.body(12, color: neo.muted)),
          const SizedBox(height: 12),
          NeoButton(
              label: 'Retry', style: NeoButtonStyle.outline, onTap: onRetry),
        ],
      ),
    );
  }
}

/// All | Series mini segmented toggle (header).
class _ViewToggle extends StatelessWidget {
  const _ViewToggle({required this.view, required this.onChanged});

  final _View view;
  final ValueChanged<_View> onChanged;

  @override
  Widget build(BuildContext context) {
    final neo = context.neo;
    return Container(
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        border: neo.border(),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final (v, label) in [(_View.all, 'All'), (_View.series, 'Series')])
            GestureDetector(
              onTap: () => onChanged(v),
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
                decoration: BoxDecoration(
                  color: view == v ? neo.ink : Colors.transparent,
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  label,
                  style: neo.display(12,
                      weight: FontWeight.w500,
                      color: view == v ? neo.bg : neo.ink),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _SearchButton extends StatelessWidget {
  const _SearchButton({required this.active, required this.onTap});

  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final neo = context.neo;
    return Semantics(
      button: true,
      label: 'Search',
      child: NeoPressable(
        onTap: onTap,
        borderRadius: 8,
        background: active ? neo.ink : neo.card,
        child: SizedBox(
          width: 44,
          height: 44,
          child: Center(
            child: Text('⌕',
                style: TextStyle(
                    fontSize: 18, color: active ? neo.bg : neo.ink)),
          ),
        ),
      ),
    );
  }
}

/// Library filter chip: ink-filled when selected, bordered, no shadow.
class _FilterChip extends StatelessWidget {
  const _FilterChip(
      {required this.label, required this.selected, required this.onTap});

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final neo = context.neo;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 7),
        decoration: BoxDecoration(
          color: selected ? neo.ink : Colors.transparent,
          border: neo.border(),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Text(
          label,
          style: neo.display(13,
              weight: FontWeight.w500, color: selected ? neo.bg : neo.ink),
        ),
      ),
    );
  }
}

/// The Continue hero: a 212px chapter-art card with a "Continue · Ch. n"
/// chip and a bottom overlay (title + listen progress + time left).
/// One detent per swipe, landing hard — a ratchet, not a glide. The stiff,
/// slightly overdamped spring settles with a thunk instead of easing in.
class _RatchetPhysics extends PageScrollPhysics {
  const _RatchetPhysics({super.parent});

  @override
  _RatchetPhysics applyTo(ScrollPhysics? ancestor) =>
      _RatchetPhysics(parent: buildParent(ancestor));

  @override
  SpringDescription get spring => SpringDescription.withDampingRatio(
        mass: 0.5,
        stiffness: 900,
        ratio: 1.1,
      );
}

/// Every in-progress book, swipeable. The actively-playing book comes
/// first; each swipe ratchets exactly one card with a haptic detent.
class _ContinueCarousel extends ConsumerStatefulWidget {
  const _ContinueCarousel();

  @override
  ConsumerState<_ContinueCarousel> createState() => _ContinueCarouselState();
}

class _ContinueCarouselState extends ConsumerState<_ContinueCarousel> {
  final PageController _controller = PageController(viewportFraction: 0.94);
  int _page = 0;

  /// First dot of the sliding 5-dot window; follows [_page] so the active
  /// dot never leaves view — advancing past the edge slides the strip.
  int _windowStart = 0;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final neo = context.neo;
    final books = ref.watch(allBooksProvider).value ?? const [];
    final progress = ref.watch(progressControllerProvider);
    final playingId = ref.watch(playerControllerProvider).bookId;

    // In progress = started with at least a minute left — anything that
    // would render "0m left" counts as finished.
    final listening = [
      for (final b in books)
        if ((progress[b.id]?.currentMs ?? 0) > 0 &&
            (b.durationMs == 0 ||
                b.durationMs - (progress[b.id]?.currentMs ?? 0) >= 60000))
          b,
    ]..sort((a, b) {
        // Now playing leads, then most recently played/updated.
        final p = (a.id == playingId ? 0 : 1).compareTo(b.id == playingId ? 0 : 1);
        if (p != 0) return p;
        final r = (progress[b.id]?.updatedAtMs ?? 0)
            .compareTo(progress[a.id]?.updatedAtMs ?? 0);
        return r != 0 ? r : a.title.compareTo(b.title);
      });
    if (listening.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          height: 212,
          child: PageView.builder(
            controller: _controller,
            physics: const _RatchetPhysics(),
            padEnds: false,
            itemCount: listening.length,
            onPageChanged: (i) {
              // The detent click.
              HapticFeedback.selectionClick();
              setState(() {
                _page = i;
                if (_page > _windowStart + 4) _windowStart = _page - 4;
                if (_page < _windowStart) _windowStart = _page;
              });
            },
            itemBuilder: (_, i) => Padding(
              padding:
                  EdgeInsets.only(right: listening.length > 1 ? 10 : 0),
              child: _ContinueCard(book: listening[i]),
            ),
          ),
        ),
        if (listening.length > 1) ...[
          const SizedBox(height: 10),
          _pager(neo, listening.length),
        ],
        const SizedBox(height: 22),
      ],
    );
  }

  /// `< · · · · · >`, centered. Up to five dots are visible through a
  /// clipped window; passing its edge slides the whole strip so the next
  /// dots glide in — the motion itself says "there's more". Arrows skip
  /// five at a time.
  Widget _pager(NeoTokens neo, int count) {
    const span = 14.0; // 8px dot + 6px gap
    final visible = count < 5 ? count : 5;
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        _pagerArrow(neo, '<', enabled: _page > 0, delta: -5, count: count),
        const SizedBox(width: 8),
        ClipRect(
          child: SizedBox(
            width: visible * span - 6,
            height: 8,
            child: Stack(
              clipBehavior: Clip.hardEdge,
              children: [
                AnimatedPositioned(
                  duration: const Duration(milliseconds: 180),
                  curve: Curves.easeOutQuart,
                  left: -_windowStart * span,
                  top: 0,
                  child: Row(
                    children: [
                      for (var i = 0; i < count; i++) ...[
                        Container(
                          width: 8,
                          height: 8,
                          decoration: BoxDecoration(
                            color:
                                i == _page ? neo.ink : Colors.transparent,
                            border: neo.border(1.2),
                            borderRadius: BorderRadius.circular(2),
                          ),
                        ),
                        if (i < count - 1) const SizedBox(width: 6),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(width: 8),
        _pagerArrow(neo, '>',
            enabled: _page < count - 1, delta: 5, count: count),
      ],
    );
  }

  Widget _pagerArrow(NeoTokens neo, String glyph,
      {required bool enabled, required int delta, required int count}) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: enabled
          ? () {
              final target = (_page + delta).clamp(0, count - 1);
              HapticFeedback.selectionClick();
              _controller.animateToPage(
                target,
                duration: const Duration(milliseconds: 220),
                curve: Curves.easeOutQuart,
              );
            }
          : null,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
        child: Text(glyph,
            style: neo.mono(12, color: enabled ? neo.ink : neo.muted)),
      ),
    );
  }
}

class _ContinueCard extends ConsumerWidget {
  const _ContinueCard({required this.book});

  final Book book;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final neo = context.neo;
    final bookId = book.id;
    final progress = ref.watch(bookProgressProvider(bookId));
    final chapter = ref.watch(chapterAtPositionProvider(bookId));
    final timeLeft = fmtDuration(
        (book.durationMs - progress.currentMs).clamp(0, book.durationMs));
    final pct = book.durationMs == 0
        ? 0.0
        : (progress.currentMs / book.durationMs).clamp(0.0, 1.0);

    return NeoPressable(
      onTap: () => context.push('/library/book/$bookId'),
      borderRadius: 12,
      background: neo.ph2,
      shadowOffset: const Offset(3, 3),
      child: SizedBox(
        height: 212,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(10),
          child: Stack(
            fit: StackFit.expand,
            children: [
              // Real cover when the book has one (chapter art replaces this
              // once image generation lands); halftone otherwise.
              if (book.coverUrl != null)
                CoverArt(coverUrl: book.coverUrl, border: false, borderRadius: 0)
              else
                const HalftonePanel(
                    border: false, borderRadius: 0, darker: true),
              Positioned(
                top: 12,
                left: 12,
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
                  decoration: BoxDecoration(
                    color: neo.card,
                    border: neo.border(),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    chapter == null
                        ? 'Continue'
                        : 'Continue · Ch. ${chapter.idx + 1}',
                    style: neo.body(11, weight: FontWeight.w500),
                  ),
                ),
              ),
              if (book.coverUrl == null)
                Positioned(
                  top: 16,
                  right: 14,
                  child: Text('chapter art', style: neo.mono(10)),
                ),
              Positioned(
                left: 10,
                right: 10,
                bottom: 10,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 12, vertical: 10),
                  decoration: BoxDecoration(
                    color: neo.card,
                    border: neo.border(),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(book.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: neo.display(17,
                              weight: FontWeight.w500, height: 1.1)),
                      const SizedBox(height: 6),
                      Row(
                        children: [
                          Expanded(
                            child: Container(
                              height: 8,
                              decoration: BoxDecoration(
                                border: neo.border(),
                                borderRadius: BorderRadius.circular(6),
                              ),
                              clipBehavior: Clip.antiAlias,
                              alignment: Alignment.centerLeft,
                              child: FractionallySizedBox(
                                widthFactor: pct,
                                child: Container(color: neo.accent),
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text('$timeLeft left',
                              style: neo.body(11, color: neo.muted)),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _BookGrid extends StatelessWidget {
  const _BookGrid({required this.books, required this.wide});

  final List<Book> books;
  final bool wide;

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: wide
          ? const SliverGridDelegateWithMaxCrossAxisExtent(
              maxCrossAxisExtent: 170,
              mainAxisSpacing: 24,
              crossAxisSpacing: 20,
              childAspectRatio: 0.5,
            )
          : const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 3,
              mainAxisSpacing: 16,
              crossAxisSpacing: 12,
              childAspectRatio: 0.5,
            ),
      itemCount: books.length,
      itemBuilder: (context, i) =>
          _BookTile(book: books[i], showAuthor: wide),
    );
  }
}

class _SeriesGroups extends StatelessWidget {
  const _SeriesGroups({required this.books, required this.wide});

  final List<Book> books;
  final bool wide;

  @override
  Widget build(BuildContext context) {
    final neo = context.neo;
    final groups = <String, List<Book>>{};
    for (final b in books) {
      groups.putIfAbsent(b.seriesName ?? 'Standalone', () => []).add(b);
    }
    final names = groups.keys.toList()
      ..sort((a, b) {
        if (a == 'Standalone') return 1;
        if (b == 'Standalone') return -1;
        return a.compareTo(b);
      });
    for (final g in groups.values) {
      g.sort((a, b) => (a.seriesNum ?? 0).compareTo(b.seriesNum ?? 0));
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final name in names) ...[
          Container(
            margin: const EdgeInsets.only(bottom: 12),
            padding: const EdgeInsets.only(bottom: 8),
            decoration: BoxDecoration(
              border:
                  Border(bottom: BorderSide(color: neo.ink, width: 1.5)),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              children: [
                Expanded(
                  child: Text(name,
                      style: neo.display(19, weight: FontWeight.w500)),
                ),
                Text('${groups[name]!.length}',
                    style: neo.body(12, color: neo.muted)),
              ],
            ),
          ),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: wide
                ? const SliverGridDelegateWithMaxCrossAxisExtent(
                    maxCrossAxisExtent: 170,
                    mainAxisSpacing: 24,
                    crossAxisSpacing: 20,
                    childAspectRatio: 0.5,
                  )
                : const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 3,
                    mainAxisSpacing: 16,
                    crossAxisSpacing: 12,
                    childAspectRatio: 0.5,
                  ),
            itemCount: groups[name]!.length,
            itemBuilder: (context, i) => _BookTile(
              book: groups[name]![i],
              showAuthor: wide,
              showSeriesNum: true,
            ),
          ),
          const SizedBox(height: 24),
        ],
      ],
    );
  }
}

class _BookTile extends ConsumerWidget {
  const _BookTile({
    required this.book,
    this.showAuthor = false,
    this.showSeriesNum = false,
  });

  final Book book;
  final bool showAuthor;
  final bool showSeriesNum;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final neo = context.neo;
    final status = ref.watch(companionStatusProvider(book.id));
    final String processingLabel;
    if (mockSignedIn) {
      final qprog = ref.watch(pipelineControllerProvider
          .select((q) => q.current?.progress.floor() ?? 0));
      processingLabel = '$qprog% drawn';
    } else {
      final jp = ref.watch(bookJobProgressProvider(book.id));
      processingLabel = jp.total == 0
          ? 'Processing'
          : '${(jp.done / jp.total * 100).floor()}% processed';
    }
    final (statusLabel, statusColor) = switch (status) {
      CompanionStatus.ready => ('Ready', neo.muted),
      CompanionStatus.processing => (processingLabel, neo.accentText),
      CompanionStatus.queued => ('Queued', neo.accentText),
      CompanionStatus.paused => ('Paused', neo.accentText),
      CompanionStatus.failed => ('Failed', neo.danger),
      CompanionStatus.none => ('', neo.muted),
    };
    final routesToQueue = mockSignedIn &&
        (status == CompanionStatus.queued ||
            status == CompanionStatus.paused);
    return GestureDetector(
      onTap: () => routesToQueue
          ? context.go('/queue')
          : context.push('/library/book/${book.id}'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AspectRatio(
            aspectRatio: 2 / 3,
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                Positioned.fill(
                  child: CoverArt(coverUrl: book.coverUrl),
                ),
                if (showSeriesNum && book.seriesNum != null)
                  Positioned(
                    top: -8,
                    left: -6,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 7, vertical: 1),
                      decoration: BoxDecoration(
                        color: neo.card,
                        border: neo.border(),
                        borderRadius: BorderRadius.circular(5),
                      ),
                      child: Text('${book.seriesNum}',
                          style: neo.body(11, weight: FontWeight.w600)),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 6),
          Text(book.title,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style:
                  neo.display(13, weight: FontWeight.w500, height: 1.15)),
          if (showAuthor)
            Text(book.author,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: neo.body(11, color: neo.muted)),
          if (statusLabel.isNotEmpty)
            Text(statusLabel,
                style: neo.body(11, weight: FontWeight.w500, color: statusColor)),
        ],
      ),
    );
  }
}
