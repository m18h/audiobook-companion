import 'dart:io';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../core/abs/token_controller.dart';
import '../../../core/db/db_provider.dart';
import '../../../core/companion/companion_api.dart';
import '../../../core/design_system/neo_tokens.dart';
import '../../../core/design_system/widgets/halftone.dart';
import '../../../core/utils/mock_flags.dart';
import '../../entities/application/companion_providers.dart';
import '../image_prompts.dart';

part 'companion_art.g.dart';

String _slot(String kind, String targetId, int variantIndex) =>
    '$kind/$targetId/$variantIndex';

/// slot → image location for every generated image of a book: a file path
/// for on-device art, an `http(s)` URL for server art (rows mirrored with
/// an empty path). One stream for the whole book so a screen full of
/// portraits doesn't open a query each.
///
/// All art is drawn from what is known at the end of its chapter (a
/// portrait: the chapter that introduces them), so it is left out until that
/// chapter is finished.
@riverpod
Stream<Map<String, String>> bookArtPaths(Ref ref, String bookId) {
  if (mockSignedIn) return Stream.value(const {});
  final server = ref.watch(companionApiProvider);
  final revealed = ref.watch(revealedChapterProvider(bookId));
  return ref.watch(appDatabaseProvider).watchImageAssets(bookId).map((rows) => {
        for (final r in rows)
          if (r.chapterIdx <= revealed)
            if (r.filePath.isNotEmpty)
              _slot(r.kind, r.targetId, r.variantIndex): r.filePath
            else if (server != null)
              _slot(r.kind, r.targetId, r.variantIndex):
                  server.imageUrl(bookId, r.id),
      });
}

/// Generated companion art, with the halftone placeholder as the stand-in
/// until the image exists. Same visual contract as [HalftonePanel] so it
/// drops into the existing layouts unchanged.
class CompanionArt extends ConsumerWidget {
  const CompanionArt({
    super.key,
    required this.bookId,
    required this.kind,
    required this.targetId,
    this.variantIndex = 0,
    this.label,
    this.darker = false,
    this.pitch = 10,
    this.borderRadius = 12,
    this.tilt = 0,
    this.border = true,
    this.fit = BoxFit.cover,
    this.child,
  });

  /// Chapter art for chapter N: `CompanionArt.chapter(bookId, n)`.
  factory CompanionArt.chapter(
    String bookId,
    int chapterIdx, {
    String? label,
    double pitch = 10,
    double borderRadius = 12,
    double tilt = 0,
    bool border = true,
    BoxFit fit = BoxFit.cover,
    Widget? child,
  }) =>
      CompanionArt(
        bookId: bookId,
        kind: ImageKind.chapterArt.name,
        targetId: 'ch$chapterIdx',
        label: label,
        pitch: pitch,
        borderRadius: borderRadius,
        tilt: tilt,
        border: border,
        fit: fit,
        child: child,
      );

  final String bookId;
  final String kind;
  final String targetId;
  final int variantIndex;
  final String? label;
  final bool darker;
  final double pitch;
  final double borderRadius;
  final double tilt;
  final bool border;
  final BoxFit fit;
  final Widget? child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final path = ref
        .watch(bookArtPathsProvider(bookId))
        .value?[_slot(kind, targetId, variantIndex)];
    if (path == null) {
      return HalftonePanel(
        label: label,
        darker: darker,
        pitch: pitch,
        borderRadius: borderRadius,
        tilt: tilt,
        border: border,
        child: child,
      );
    }
    final neo = context.neo;
    final framed = Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(borderRadius),
        border: border ? neo.border() : null,
        boxShadow: border ? neo.shadow() : null,
      ),
      clipBehavior: Clip.antiAlias,
      child: _ArtImage(path: path, fit: fit, child: child),
    );
    return tilt == 0
        ? framed
        : Transform.rotate(angle: tilt * 3.14159 / 180, child: framed);
  }
}

/// File- or server-backed image that survives regeneration by keying the
/// widget on the path/URL (server art gets a new id per image), and
/// degrades to nothing on a bad read. Server art is fetched with the ABS
/// token and kept in the image disk cache.
class _ArtImage extends ConsumerWidget {
  const _ArtImage({required this.path, required this.fit, this.child});

  final String path;
  final BoxFit fit;
  final Widget? child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final Widget img;
    if (path.startsWith('http://') || path.startsWith('https://')) {
      final access = ref.watch(tokenControllerProvider)?.access;
      img = CachedNetworkImage(
        key: ValueKey(path),
        imageUrl: path,
        httpHeaders:
            access == null ? null : {'Authorization': 'Bearer $access'},
        fit: fit,
        width: double.infinity,
        height: double.infinity,
        fadeInDuration: const Duration(milliseconds: 120),
        placeholder: (_, _) => const SizedBox.shrink(),
        errorWidget: (_, _, _) => const SizedBox.shrink(),
      );
    } else {
      img = Image.file(
        File(path),
        key: ValueKey(path),
        fit: fit,
        width: double.infinity,
        height: double.infinity,
        errorBuilder: (_, _, _) => const SizedBox.shrink(),
        frameBuilder: (_, child, frame, wasSync) => wasSync || frame != null
            ? child
            : const SizedBox.shrink(),
      );
    }
    return child == null ? img : Stack(fit: StackFit.expand, children: [img, child!]);
  }
}
