import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../neo_tokens.dart';

/// The signature spoiler scrubber: pseudo-random waveform bars with a
/// draggable accent playhead. Bars left of the head are ink, right are
/// tickoff ("sealed").
class WaveformScrubber extends StatefulWidget {
  const WaveformScrubber({
    super.key,
    required this.progress,
    required this.onScrub,
    this.barCount = 48,
  });

  /// 0..1 — the furthest-listened fraction.
  final double progress;

  /// Called once, where the drag ends. A tap does nothing: moving the line
  /// unseals everything before it, so it has to be deliberate.
  final ValueChanged<double> onScrub;
  final int barCount;

  /// Deterministic bar heights, matching the prototype's recipe.
  static double barHeight(int i) =>
      35 + 60 * (math.sin(i * 1.7) * math.cos(i * 0.6)).abs();

  @override
  State<WaveformScrubber> createState() => _WaveformScrubberState();
}

class _WaveformScrubberState extends State<WaveformScrubber> {
  /// Where the finger is, while dragging.
  double? _dragged;

  @override
  Widget build(BuildContext context) {
    final neo = context.neo;
    final barCount = widget.barCount;
    final progress = _dragged ?? widget.progress;
    return LayoutBuilder(builder: (context, constraints) {
      final width = constraints.maxWidth;
      return GestureDetector(
        behavior: HitTestBehavior.opaque,
        onHorizontalDragUpdate: (d) => setState(
            () => _dragged = (d.localPosition.dx / width).clamp(0.0, 1.0)),
        onHorizontalDragEnd: (_) {
          final to = _dragged;
          setState(() => _dragged = null);
          if (to != null) widget.onScrub(to);
        },
        onHorizontalDragCancel: () => setState(() => _dragged = null),
        child: SizedBox(
          height: 58,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Positioned.fill(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    for (var i = 0; i < barCount; i++)
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 1),
                          child: FractionallySizedBox(
                            heightFactor: WaveformScrubber.barHeight(i) / 100,
                            child: Container(
                              decoration: BoxDecoration(
                                color: (i + 0.5) / barCount <= progress
                                    ? neo.ink
                                    : neo.tickoff,
                                borderRadius: BorderRadius.circular(2),
                              ),
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              Positioned(
                left: (progress * width - 3).clamp(0.0, math.max(0, width - 6)),
                top: -6,
                bottom: -6,
                child: Container(
                  width: 6,
                  decoration: BoxDecoration(
                    color: neo.accent,
                    borderRadius: BorderRadius.circular(3),
                    border: neo.border(1.2),
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    });
  }
}
