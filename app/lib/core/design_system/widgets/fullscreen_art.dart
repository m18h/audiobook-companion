import 'package:flutter/material.dart';

import '../neo_tokens.dart';

/// Fullscreen art viewer: dark scrim over everything (root navigator, so the
/// tab bar / mini player are covered too), a title chip, and the artwork
/// centered — at its own intrinsic aspect ratio when [aspectRatio] is null
/// (real images, BoxFit.contain — nothing cropped), or boxed to a given
/// ratio (halftone placeholders, which have no intrinsic size).
///
/// Supports pinch-zoom and pan (up to 5×) and double-tap to zoom. A single
/// tap closes when unzoomed, or resets the zoom first when zoomed in.
Future<void> showFullscreenArt(
  BuildContext context, {
  required String title,
  required Widget art,
  double? aspectRatio,
}) {
  final reduceMotion = MediaQuery.of(context).disableAnimations;
  return showGeneralDialog<void>(
    context: context,
    useRootNavigator: true,
    barrierDismissible: false,
    barrierColor: Colors.transparent,
    transitionDuration: Duration(milliseconds: reduceMotion ? 0 : 150),
    transitionBuilder: (_, anim, _, child) =>
        FadeTransition(opacity: anim, child: child),
    pageBuilder: (dialogContext, _, _) => _FullscreenArtOverlay(
      title: title,
      art: art,
      aspectRatio: aspectRatio,
      onClose: () => Navigator.of(dialogContext).pop(),
    ),
  );
}

class _FullscreenArtOverlay extends StatefulWidget {
  const _FullscreenArtOverlay({
    required this.title,
    required this.art,
    required this.aspectRatio,
    required this.onClose,
  });

  final String title;
  final Widget art;
  final double? aspectRatio;
  final VoidCallback onClose;

  @override
  State<_FullscreenArtOverlay> createState() => _FullscreenArtOverlayState();
}

class _FullscreenArtOverlayState extends State<_FullscreenArtOverlay> {
  final TransformationController _transform = TransformationController();
  TapDownDetails? _doubleTapDetails;

  @override
  void dispose() {
    _transform.dispose();
    super.dispose();
  }

  bool get _isZoomed => _transform.value.getMaxScaleOnAxis() > 1.05;

  void _handleTap() {
    if (_isZoomed) {
      // First tap while zoomed resets the view; second closes.
      setState(() => _transform.value = Matrix4.identity());
    } else {
      widget.onClose();
    }
  }

  void _handleDoubleTap() {
    if (_isZoomed) {
      setState(() => _transform.value = Matrix4.identity());
      return;
    }
    final position = _doubleTapDetails?.localPosition;
    const scale = 2.5;
    if (position == null) {
      setState(() => _transform.value = Matrix4.identity()
        ..scaleByDouble(scale, scale, 1, 1));
      return;
    }
    // Zoom centered on the tapped point.
    setState(() {
      _transform.value = Matrix4.identity()
        ..translateByDouble(
            -position.dx * (scale - 1), -position.dy * (scale - 1), 0, 1)
        ..scaleByDouble(scale, scale, 1, 1);
    });
  }

  @override
  Widget build(BuildContext context) {
    final neo = context.neo;
    final boxed = widget.aspectRatio != null;
    // Dialogs have no Material ancestor — without this, Text falls back to
    // the yellow-underline debug style.
    return Material(
      type: MaterialType.transparency,
      child: Container(
        color: const Color(0xF20A090E),
        child: Column(
          children: [
            SafeArea(
              bottom: false,
              child: Column(
                children: [
                  const SizedBox(height: 14),
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: neo.card,
                      borderRadius: BorderRadius.circular(16),
                      border: neo.border(1.2),
                    ),
                    child: Text(widget.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: neo.mono(11, color: neo.ink)),
                  ),
                  const SizedBox(height: 8),
                  Text('pinch or double-tap to zoom · tap to close',
                      style: neo.mono(9, color: const Color(0xFFA6A1AE))),
                ],
              ),
            ),
            Expanded(
              child: GestureDetector(
                onTap: _handleTap,
                onDoubleTapDown: (d) => _doubleTapDetails = d,
                onDoubleTap: _handleDoubleTap,
                child: InteractiveViewer(
                  transformationController: _transform,
                  minScale: 1,
                  maxScale: 5,
                  clipBehavior: Clip.none,
                  child: Center(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: boxed
                          ? AspectRatio(
                              aspectRatio: widget.aspectRatio!,
                              child: widget.art,
                            )
                          // Fill the box and let BoxFit.contain letterbox —
                          // same visual as intrinsic sizing, but the layout
                          // doesn't jump when a hi-res image replaces its
                          // lower-res preview.
                          : SizedBox.expand(child: widget.art),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
