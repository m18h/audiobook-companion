import 'package:flutter/material.dart';

import '../neo_tokens.dart';

/// The halftone-dot art placeholder: a dot field over a paper tone with an
/// optional mono micro-label. Stands in for all not-yet-generated art.
class HalftonePanel extends StatelessWidget {
  const HalftonePanel({
    super.key,
    this.label,
    this.darker = false,
    this.pitch = 10,
    this.borderRadius = 12,
    this.tilt = 0,
    this.border = true,
    this.child,
  });

  final String? label;
  final bool darker;
  final double pitch;
  final double borderRadius;

  /// Rotation in degrees for the pinned-photo feel.
  final double tilt;
  final bool border;
  final Widget? child;

  @override
  Widget build(BuildContext context) {
    final neo = context.neo;
    Widget panel = Container(
      decoration: BoxDecoration(
        color: darker ? neo.ph2 : neo.ph,
        borderRadius: BorderRadius.circular(borderRadius),
        border: border ? neo.border() : null,
        boxShadow: border ? neo.shadow() : null,
      ),
      clipBehavior: Clip.antiAlias,
      child: CustomPaint(
        painter: _HalftonePainter(color: neo.dot, pitch: pitch),
        child: Stack(
          fit: StackFit.expand,
          children: [
            ?child,
            if (label != null)
              Align(
                alignment: Alignment.bottomLeft,
                child: Padding(
                  padding: const EdgeInsets.all(8),
                  child: Text(label!, style: neo.mono(10)),
                ),
              ),
          ],
        ),
      ),
    );
    if (tilt != 0) {
      panel = Transform.rotate(angle: tilt * 3.14159 / 180, child: panel);
    }
    return panel;
  }
}

class _HalftonePainter extends CustomPainter {
  _HalftonePainter({required this.color, required this.pitch});

  final Color color;
  final double pitch;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = color;
    for (var x = pitch / 2; x < size.width; x += pitch) {
      for (var y = pitch / 2; y < size.height; y += pitch) {
        canvas.drawCircle(Offset(x, y), 1.2, paint);
      }
    }
  }

  @override
  bool shouldRepaint(_HalftonePainter old) =>
      old.color != color || old.pitch != pitch;
}

/// Circular character avatar (halftone placeholder until portraits exist).
class CharacterAvatar extends StatelessWidget {
  const CharacterAvatar({
    super.key,
    required this.initials,
    this.size = 32,
    this.onTap,
  });

  final String initials;
  final double size;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final neo = context.neo;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: neo.ph2,
          shape: BoxShape.circle,
          border: neo.border(),
        ),
        alignment: Alignment.center,
        child: Text(
          initials,
          style: neo.display(size * 0.34, weight: FontWeight.w600),
        ),
      ),
    );
  }
}
