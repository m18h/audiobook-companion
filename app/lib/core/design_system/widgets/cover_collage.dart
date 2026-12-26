import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../neo_tokens.dart';
import 'halftone.dart';

/// Sign-in artwork: a fanned row of covers for made-up books. Drawn in code
/// because real covers belong to their publishers.
class CoverCollage extends StatelessWidget {
  const CoverCollage({super.key});

  @override
  Widget build(BuildContext context) {
    final neo = context.neo;
    return ExcludeSemantics(
      child: HalftonePanel(
        tilt: -1,
        child: CustomPaint(painter: _CollagePainter(outline: neo.ink)),
      ),
    );
  }
}

// The covers are pictures, so they keep their colors in both themes.
const _ink = Color(0xFF17151C);
const _paper = Color(0xFFF7F5F0);
final _cobalt = NeoAccent.byName('Cobalt').base;
final _coral = NeoAccent.byName('Coral').base;
final _jade = NeoAccent.byName('Jade').base;
final _violet = NeoAccent.byName('Violet').base;
final _pink = NeoAccent.byName('Pink').base;

/// Paints on a 100×140 cover.
typedef _Art = void Function(Canvas canvas, Paint fill, Paint line);

class _Cover {
  const _Cover(this.title, this.background, this.titleColor, this.art);

  final String title;
  final Color background;
  final Color titleColor;
  final _Art art;
}

/// Left to right; the middle one is on top.
final _covers = [
  _Cover('Under\nNinety Bridges', _violet, _paper, _bridges),
  _Cover('The Orchard\nUnderground', _coral, _paper, _orchard),
  _Cover('The Salt\nCartographer', _paper, _ink, _sea),
  _Cover('A Quiet\nOrbit', _ink, _paper, _orbit),
  _Cover('Winter’s\nDispatch', _jade, _paper, _winter),
];

class _CollagePainter extends CustomPainter {
  _CollagePainter({required this.outline});

  final Color outline;

  @override
  void paint(Canvas canvas, Size size) {
    final scale = size.height * 0.78 / 140;
    final middle = _covers.length ~/ 2;
    final step = (size.width - 100 * scale - 28) / (_covers.length - 1);
    // Outermost first, so each cover overlaps its outer neighbor.
    for (var ring = middle; ring >= 0; ring--) {
      for (final i in {middle - ring, middle + ring}) {
        final fan = i - middle;
        canvas
          ..save()
          ..translate(size.width / 2 + fan * step,
              size.height / 2 + fan.abs() * 3.0)
          ..rotate(fan * 4 * math.pi / 180)
          ..scale(fan == 0 ? scale * 1.08 : scale)
          ..translate(-50, -70);
        _paintCover(canvas, _covers[i]);
        canvas.restore();
      }
    }
  }

  void _paintCover(Canvas canvas, _Cover cover) {
    final frame = RRect.fromRectAndRadius(
        const Rect.fromLTWH(0, 0, 100, 140), const Radius.circular(7));
    final fill = Paint()..color = outline;
    final line = Paint()
      ..color = _ink
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.4
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    canvas
      ..drawRRect(frame.shift(const Offset(3, 3)), fill)
      ..save()
      ..clipRRect(frame)
      ..drawRect(frame.outerRect, fill..color = cover.background);
    cover.art(canvas, fill, line);
    canvas.restore();

    final title = TextPainter(
      text: TextSpan(
        text: cover.title,
        style: TextStyle(
            fontFamily: 'Fredoka',
            fontSize: 12.5,
            height: 1.05,
            fontWeight: FontWeight.w600,
            color: cover.titleColor),
      ),
      textAlign: TextAlign.center,
      textDirection: TextDirection.ltr,
    )..layout(minWidth: 96, maxWidth: 96);
    title.paint(canvas, const Offset(2, 9));
    title.dispose();

    canvas.drawRRect(
        frame,
        Paint()
          ..color = outline
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.4);
  }

  @override
  bool shouldRepaint(_CollagePainter old) => old.outline != outline;
}

/// A sun over rolling waves, with a small sailing boat.
void _sea(Canvas canvas, Paint fill, Paint line) {
  canvas
    ..drawCircle(const Offset(68, 62), 15, fill..color = _coral)
    ..drawCircle(const Offset(68, 62), 15, line);
  final hull = Path()
    ..moveTo(24, 84)
    ..lineTo(54, 84)
    ..lineTo(48, 94)
    ..lineTo(30, 94)
    ..close();
  final sail = Path()
    ..moveTo(39, 48)
    ..lineTo(39, 80)
    ..lineTo(56, 80)
    ..close();
  canvas
    ..drawPath(sail, fill..color = _paper)
    ..drawPath(sail, line)
    ..drawPath(hull, fill..color = _ink);
  for (final (y, color) in [(92.0, _cobalt), (108.0, _jade), (124.0, _cobalt)]) {
    final wave = Path()..moveTo(-10, y);
    for (var x = -10.0; x < 110; x += 24) {
      wave
        ..quadraticBezierTo(x + 6, y - 7, x + 12, y)
        ..quadraticBezierTo(x + 18, y + 7, x + 24, y);
    }
    wave
      ..lineTo(120, 150)
      ..lineTo(-10, 150)
      ..close();
    canvas
      ..drawPath(wave, fill..color = color)
      ..drawPath(wave, line);
  }
}

/// Two tiers of arches under a crescent moon.
void _bridges(Canvas canvas, Paint fill, Paint line) {
  final moon = Path.combine(
    PathOperation.difference,
    Path()..addOval(const Rect.fromLTWH(14, 42, 24, 24)),
    Path()..addOval(const Rect.fromLTWH(22, 38, 24, 24)),
  );
  canvas.drawPath(moon, fill..color = _paper);
  for (final (top, span, color) in [(74.0, 25.0, _pink), (104.0, 50.0, _paper)]) {
    final arches = Path()..fillType = PathFillType.evenOdd;
    arches.addRect(Rect.fromLTWH(-4, top, 108, 80));
    for (var x = 0.0; x < 100; x += span) {
      arches.addRRect(RRect.fromRectAndCorners(
        Rect.fromLTWH(x + span * 0.16, top + 9, span * 0.68, 80),
        topLeft: Radius.circular(span * 0.34),
        topRight: Radius.circular(span * 0.34),
      ));
    }
    canvas
      ..drawPath(arches, fill..color = color)
      ..drawPath(arches, line);
  }
}

/// A tree whose roots reach below the ground line.
void _orchard(Canvas canvas, Paint fill, Paint line) {
  canvas.drawRect(const Rect.fromLTWH(0, 100, 100, 40), fill..color = _ink);
  final trunk = Paint()
    ..color = _ink
    ..style = PaintingStyle.stroke
    ..strokeCap = StrokeCap.round
    ..strokeWidth = 6;
  canvas.drawLine(const Offset(50, 72), const Offset(50, 100), trunk);
  final roots = Paint()
    ..color = _paper
    ..style = PaintingStyle.stroke
    ..strokeCap = StrokeCap.round
    ..strokeWidth = 2.4;
  for (final dx in [-30.0, -13.0, 0.0, 13.0, 30.0]) {
    canvas.drawPath(
        Path()
          ..moveTo(50, 101)
          ..quadraticBezierTo(50 + dx * 0.9, 106, 50 + dx, 128),
        roots);
  }
  for (final (x, y, r) in [(34.0, 70.0, 14.0), (66.0, 70.0, 14.0), (50.0, 58.0, 17.0)]) {
    canvas
      ..drawCircle(Offset(x, y), r, fill..color = _jade)
      ..drawCircle(Offset(x, y), r, line);
  }
  for (final o in const [Offset(32, 72), Offset(50, 54), Offset(67, 68)]) {
    canvas.drawCircle(o, 3.4, fill..color = _paper);
  }
}

/// A ringed planet among stars.
void _orbit(Canvas canvas, Paint fill, Paint line) {
  for (final (x, y, r) in [
    (16.0, 54.0, 1.6), (82.0, 50.0, 2.2), (24.0, 118.0, 2.2),
    (74.0, 124.0, 1.6), (88.0, 104.0, 1.4), (12.0, 88.0, 1.4),
  ]) {
    canvas.drawCircle(Offset(x, y), r, fill..color = _paper);
  }
  final ring = Paint()
    ..color = _pink
    ..style = PaintingStyle.stroke
    ..strokeWidth = 5;
  const oval = Rect.fromLTWH(-38, -11, 76, 22);
  canvas
    ..save()
    ..translate(50, 86)
    ..rotate(-0.35)
    ..drawOval(oval, ring)
    ..drawCircle(Offset.zero, 22, fill..color = _cobalt)
    // The near half of the ring passes in front of the planet.
    ..drawArc(oval, 0, math.pi, false, ring)
    ..restore();
}

/// Snowy peaks behind a sealed letter.
void _winter(Canvas canvas, Paint fill, Paint line) {
  for (final (x, y, w) in [(28.0, 56.0, 40.0), (72.0, 48.0, 48.0)]) {
    final peak = Path()
      ..moveTo(x, y)
      ..lineTo(x + w, y + w * 1.3)
      ..lineTo(x - w, y + w * 1.3)
      ..close();
    final snow = Path()
      ..moveTo(x, y)
      ..lineTo(x + w * 0.3, y + w * 0.39)
      ..lineTo(x + w * 0.1, y + w * 0.3)
      ..lineTo(x - w * 0.08, y + w * 0.42)
      ..lineTo(x - w * 0.3, y + w * 0.39)
      ..close();
    canvas
      ..drawPath(peak, fill..color = _cobalt)
      ..drawPath(peak, line)
      ..drawPath(snow, fill..color = _paper)
      ..drawPath(snow, line);
  }
  const letter = Rect.fromLTWH(24, 94, 52, 32);
  final flap = Path()
    ..moveTo(letter.left, letter.top)
    ..lineTo(50, 112)
    ..lineTo(letter.right, letter.top);
  canvas
    ..drawRect(letter, fill..color = _paper)
    ..drawRect(letter, line)
    ..drawPath(flap, line)
    ..drawCircle(const Offset(50, 112), 5, fill..color = _coral)
    ..drawCircle(const Offset(50, 112), 5, line);
}
