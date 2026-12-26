import 'package:flutter/material.dart';

import '../neo_tokens.dart';

/// The logo mark (from prototypes/Brand Card.html): an open book
/// under an arc, with accent side-pads. Drawn in a 100×100 viewbox.
class BrandMark extends StatelessWidget {
  const BrandMark({
    super.key,
    this.size = 34,
    this.stroke,
    this.pageFill,
    this.padFill,
    this.strokeWidth = 5,
  });

  final double size;

  /// Line color (defaults to ink).
  final Color? stroke;

  /// Book-page fill (defaults to card).
  final Color? pageFill;

  /// Side-pad fill (defaults to accent).
  final Color? padFill;

  final double strokeWidth;

  @override
  Widget build(BuildContext context) {
    final neo = context.neo;
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: BrandMarkPainter(
          stroke: stroke ?? neo.ink,
          pageFill: pageFill ?? neo.card,
          padFill: padFill ?? neo.accent,
          strokeWidth: strokeWidth,
        ),
      ),
    );
  }
}

class BrandMarkPainter extends CustomPainter {
  BrandMarkPainter({
    required this.stroke,
    required this.pageFill,
    required this.padFill,
    required this.strokeWidth,
  });

  final Color stroke;
  final Color pageFill;
  final Color padFill;
  final double strokeWidth;

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width / 100;
    canvas.scale(s);

    final line = Paint()
      ..color = stroke
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    final page = Paint()..color = pageFill;
    final pad = Paint()..color = padFill;

    // Arc: M22 40 C22 10 78 10 78 40
    final arc = Path()
      ..moveTo(22, 40)
      ..cubicTo(22, 10, 78, 10, 78, 40);

    // Left page: M50 42 C40 35 28 34 18 37 V74 C28 71 40 72 50 79 Z
    final left = Path()
      ..moveTo(50, 42)
      ..cubicTo(40, 35, 28, 34, 18, 37)
      ..lineTo(18, 74)
      ..cubicTo(28, 71, 40, 72, 50, 79)
      ..close();

    // Right page: M50 42 C60 35 72 34 82 37 V74 C72 71 60 72 50 79 Z
    final right = Path()
      ..moveTo(50, 42)
      ..cubicTo(60, 35, 72, 34, 82, 37)
      ..lineTo(82, 74)
      ..cubicTo(72, 71, 60, 72, 50, 79)
      ..close();

    // Side pads: rect 8,40 13×28 r6 and 79,40 13×28 r6
    final leftPad = RRect.fromRectAndRadius(
        const Rect.fromLTWH(8, 40, 13, 28), const Radius.circular(6));
    final rightPad = RRect.fromRectAndRadius(
        const Rect.fromLTWH(79, 40, 13, 28), const Radius.circular(6));

    canvas.drawPath(arc, line);
    canvas.drawPath(left, page);
    canvas.drawPath(left, line);
    canvas.drawPath(right, page);
    canvas.drawPath(right, line);
    canvas.drawLine(const Offset(50, 42), const Offset(50, 79), line);
    // The brand SVG's rects inherit the ink stroke — fill AND outline.
    canvas.drawRRect(leftPad, pad);
    canvas.drawRRect(leftPad, line);
    canvas.drawRRect(rightPad, pad);
    canvas.drawRRect(rightPad, line);
  }

  @override
  bool shouldRepaint(BrandMarkPainter old) =>
      old.stroke != stroke ||
      old.pageFill != pageFill ||
      old.padFill != padFill ||
      old.strokeWidth != strokeWidth;
}

/// The wordmark: "Audiobook" on top of "Companion", with an accent-colored "o".
class BrandWordmark extends StatelessWidget {
  const BrandWordmark({super.key, this.fontSize = 18, this.color});

  final double fontSize;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final neo = context.neo;
    final base = neo.display(fontSize, weight: FontWeight.w600,
        color: color ?? neo.ink);
    return Text.rich(
      TextSpan(children: [
        TextSpan(text: 'Audiobook\nC', style: base),
        TextSpan(text: 'o', style: base.copyWith(color: neo.accentText)),
        TextSpan(text: 'mpanion', style: base),
      ]),
      style: TextStyle(letterSpacing: fontSize * -0.02),
      strutStyle: StrutStyle(
          fontSize: fontSize, height: 1, forceStrutHeight: true),
    );
  }
}
