import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/abs/token_controller.dart';
import '../../../../core/design_system/neo_tokens.dart';
import '../../../../core/design_system/widgets/halftone.dart';

/// A book cover in the standard Neo frame: real ABS art when a URL exists
/// (authenticated via Bearer header), halftone placeholder otherwise and
/// while loading / on error.
class CoverArt extends ConsumerWidget {
  const CoverArt({
    super.key,
    required this.coverUrl,
    this.borderRadius = 8,
    this.border = true,
    this.pitch = 8,
    this.fit = BoxFit.cover,
    this.previewUrl,
  });

  final String? coverUrl;
  final double borderRadius;
  final bool border;
  final double pitch;

  /// Use [BoxFit.contain] in fullscreen viewers so nothing is cropped.
  final BoxFit fit;

  /// An already-cached lower-res variant shown while [coverUrl] loads —
  /// the fullscreen viewer passes the thumbnail URL so a hi-res fetch
  /// doesn't leave the screen empty.
  final String? previewUrl;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final neo = context.neo;
    final url = coverUrl;
    if (url == null) {
      return HalftonePanel(
          pitch: pitch, borderRadius: borderRadius, border: border);
    }
    final access = ref.watch(tokenControllerProvider)?.access;
    final headers =
        access == null ? null : {'Authorization': 'Bearer $access'};
    // While the main URL loads (or if it fails), the preview — a cache hit
    // when the caller chose it well — keeps the frame filled.
    Widget fallback() => previewUrl == null
        ? HalftonePanel(pitch: pitch, borderRadius: 0, border: false)
        : CachedNetworkImage(
            imageUrl: previewUrl!,
            httpHeaders: headers,
            fit: fit,
            fadeInDuration: Duration.zero,
            placeholder: (_, _) =>
                HalftonePanel(pitch: pitch, borderRadius: 0, border: false),
            errorWidget: (_, _, _) =>
                HalftonePanel(pitch: pitch, borderRadius: 0, border: false),
          );
    final image = CachedNetworkImage(
      imageUrl: url,
      httpHeaders: headers,
      fit: fit,
      fadeInDuration: const Duration(milliseconds: 120),
      placeholder: (_, _) => fallback(),
      errorWidget: (_, _, _) => fallback(),
    );
    if (!border) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(borderRadius),
        child: image,
      );
    }
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(borderRadius),
        border: neo.border(),
        boxShadow: neo.shadow(),
      ),
      clipBehavior: Clip.antiAlias,
      child: image,
    );
  }
}
