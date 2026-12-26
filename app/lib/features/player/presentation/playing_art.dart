import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/design_system/neo_tokens.dart';
import '../../ai/image_prompts.dart';
import '../../ai/presentation/companion_art.dart';
import '../../library/domain/book.dart';
import '../../library/presentation/widgets/cover_art.dart';

/// What a player surface shows for the current chapter: its art once that is
/// unlocked, the book's cover until then.
class PlayingArt extends ConsumerWidget {
  const PlayingArt({
    super.key,
    required this.book,
    required this.chapter,
    this.borderRadius = 8,
    this.border = true,
    this.fit = BoxFit.cover,
  });

  final Book book;
  final Chapter? chapter;
  final double borderRadius;
  final bool border;
  final BoxFit fit;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final idx = chapter?.idx;
    final unlocked = idx != null &&
        ref.watch(bookArtPathsProvider(book.id).select((art) =>
            art.value?.containsKey('${ImageKind.chapterArt.name}/ch$idx/0') ??
            false));
    return unlocked
        ? CompanionArt.chapter(book.id, idx,
            borderRadius: borderRadius, border: border, fit: fit)
        : CoverArt(
            coverUrl: book.coverUrl,
            borderRadius: borderRadius,
            border: border,
            fit: fit,
          );
  }
}

/// Play/pause icon; a spinner while the audio is on its way.
class PlayGlyph extends StatelessWidget {
  const PlayGlyph({
    super.key,
    required this.playing,
    required this.loading,
    required this.size,
  });

  final bool playing;
  final bool loading;
  final double size;

  @override
  Widget build(BuildContext context) {
    final neo = context.neo;
    if (playing && loading) {
      return Center(
        child: SizedBox.square(
          dimension: size * 0.7,
          child: CircularProgressIndicator(color: neo.inv, strokeWidth: 2.5),
        ),
      );
    }
    return Icon(playing ? Icons.pause : Icons.play_arrow,
        color: neo.inv, size: size);
  }
}
