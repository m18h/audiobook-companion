import 'package:flutter/material.dart';

import '../neo_tokens.dart';

/// Press behavior shared by all interactive Neo surfaces: the element
/// translates into its hard shadow while pressed (never a ripple).
class NeoPressable extends StatefulWidget {
  const NeoPressable({
    super.key,
    required this.child,
    this.onTap,
    this.shadowOffset = const Offset(2, 2),
    this.borderRadius = 12,
    this.background,
    this.borderColor,
    this.borderWidth = 1.5,
    this.padding = EdgeInsets.zero,
  });

  final Widget child;
  final VoidCallback? onTap;
  final Offset shadowOffset;
  final double borderRadius;
  final Color? background;
  final Color? borderColor;
  final double borderWidth;
  final EdgeInsetsGeometry padding;

  @override
  State<NeoPressable> createState() => _NeoPressableState();
}

class _NeoPressableState extends State<NeoPressable> {
  bool _down = false;

  @override
  Widget build(BuildContext context) {
    final neo = context.neo;
    final pressed = _down && widget.onTap != null;
    final dx = widget.shadowOffset.dx;
    final dy = widget.shadowOffset.dy;
    final reduceMotion = MediaQuery.of(context).disableAnimations;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapDown: widget.onTap == null ? null : (_) => setState(() => _down = true),
      onTapCancel: () => setState(() => _down = false),
      onTapUp: (_) => setState(() => _down = false),
      onTap: widget.onTap,
      child: AnimatedContainer(
        duration: Duration(milliseconds: reduceMotion ? 0 : 70),
        transform: pressed
            ? Matrix4.translationValues(dx * 0.75, dy * 0.75, 0)
            : Matrix4.identity(),
        padding: widget.padding,
        decoration: BoxDecoration(
          color: widget.background ?? neo.card,
          borderRadius: BorderRadius.circular(widget.borderRadius),
          border: Border.all(
            color: widget.borderColor ?? neo.ink,
            width: widget.borderWidth,
          ),
          boxShadow: [
            BoxShadow(
              color: neo.ink,
              offset: pressed ? Offset(dx * 0.25, dy * 0.25) : widget.shadowOffset,
            ),
          ],
        ),
        child: widget.child,
      ),
    );
  }
}

/// Static bordered card with the hard offset shadow.
class NeoCard extends StatelessWidget {
  const NeoCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.borderRadius = 14,
    this.background,
    this.shadowOffset = const Offset(2, 2),
    this.onTap,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final double borderRadius;
  final Color? background;
  final Offset shadowOffset;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final neo = context.neo;
    if (onTap != null) {
      return NeoPressable(
        onTap: onTap,
        borderRadius: borderRadius,
        background: background,
        shadowOffset: shadowOffset,
        padding: padding,
        child: child,
      );
    }
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: background ?? neo.card,
        borderRadius: BorderRadius.circular(borderRadius),
        border: neo.border(),
        boxShadow: [BoxShadow(color: neo.ink, offset: shadowOffset)],
      ),
      child: child,
    );
  }
}

/// Dashed-border card for sealed/locked content.
class NeoSealedCard extends StatelessWidget {
  const NeoSealedCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.borderRadius = 14,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final double borderRadius;

  @override
  Widget build(BuildContext context) {
    final neo = context.neo;
    return CustomPaint(
      foregroundPainter: _DashedBorderPainter(color: neo.dash, radius: borderRadius),
      child: Container(
        padding: padding,
        decoration: BoxDecoration(
          color: neo.bg,
          borderRadius: BorderRadius.circular(borderRadius),
        ),
        child: child,
      ),
    );
  }
}

class _DashedBorderPainter extends CustomPainter {
  _DashedBorderPainter({required this.color, required this.radius});

  final Color color;
  final double radius;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;
    final rrect = RRect.fromRectAndRadius(
      Offset.zero & size,
      Radius.circular(radius),
    );
    final path = Path()..addRRect(rrect);
    const dash = 6.0;
    const gap = 5.0;
    for (final metric in path.computeMetrics()) {
      var d = 0.0;
      while (d < metric.length) {
        canvas.drawPath(metric.extractPath(d, d + dash), paint);
        d += dash + gap;
      }
    }
  }

  @override
  bool shouldRepaint(_DashedBorderPainter old) =>
      old.color != color || old.radius != radius;
}

enum NeoButtonStyle { filled, outline }

class NeoButton extends StatelessWidget {
  const NeoButton({
    super.key,
    required this.label,
    this.onTap,
    this.style = NeoButtonStyle.filled,
    this.expand = false,
    this.leading,
  });

  final String label;
  final VoidCallback? onTap;
  final NeoButtonStyle style;
  final bool expand;
  final Widget? leading;

  @override
  Widget build(BuildContext context) {
    final neo = context.neo;
    final filled = style == NeoButtonStyle.filled;
    final fg = filled ? neo.inv : neo.ink;
    final enabled = onTap != null;
    return Opacity(
      opacity: enabled ? 1 : 0.5,
      child: NeoPressable(
        onTap: onTap,
        background: filled ? neo.accent : neo.card,
        borderRadius: 12,
        shadowOffset: const Offset(0, 3),
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 13),
        child: Row(
          mainAxisSize: expand ? MainAxisSize.max : MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (leading != null) ...[leading!, const SizedBox(width: 8)],
            Text(label,
                style: neo.display(15, weight: FontWeight.w600, color: fg)),
          ],
        ),
      ),
    );
  }
}

class NeoChip extends StatelessWidget {
  const NeoChip({
    super.key,
    required this.label,
    this.onTap,
    this.selected = false,
    this.mono = false,
  });

  final String label;
  final VoidCallback? onTap;
  final bool selected;
  final bool mono;

  @override
  Widget build(BuildContext context) {
    final neo = context.neo;
    final bg = selected ? neo.accent : neo.card;
    final fg = selected ? neo.inv : neo.ink;
    return NeoPressable(
      onTap: onTap,
      background: bg,
      borderRadius: 10,
      shadowOffset: const Offset(1.5, 1.5),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
      child: Text(
        label,
        style: mono
            ? neo.mono(11, color: fg)
            : neo.display(13, weight: FontWeight.w500, color: fg),
      ),
    );
  }
}

class NeoSegmented<T> extends StatelessWidget {
  const NeoSegmented({
    super.key,
    required this.options,
    required this.labelOf,
    required this.selected,
    required this.onChanged,
  });

  final List<T> options;
  final String Function(T) labelOf;
  final T selected;
  final ValueChanged<T> onChanged;

  @override
  Widget build(BuildContext context) {
    final neo = context.neo;
    return Container(
      decoration: BoxDecoration(
        color: neo.card,
        borderRadius: BorderRadius.circular(12),
        border: neo.border(),
        boxShadow: neo.shadow(),
      ),
      padding: const EdgeInsets.all(3),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final o in options)
            Expanded(
              child: GestureDetector(
                onTap: () => onChanged(o),
                child: Container(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  decoration: BoxDecoration(
                    color: o == selected ? neo.ink : Colors.transparent,
                    borderRadius: BorderRadius.circular(9),
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    labelOf(o),
                    style: neo.display(13,
                        weight: FontWeight.w500,
                        color: o == selected ? neo.bg : neo.muted),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class NeoToggle extends StatelessWidget {
  const NeoToggle({super.key, required this.value, required this.onChanged});

  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final neo = context.neo;
    final reduceMotion = MediaQuery.of(context).disableAnimations;
    return Semantics(
      toggled: value,
      child: GestureDetector(
        onTap: () => onChanged(!value),
        child: AnimatedContainer(
          duration: Duration(milliseconds: reduceMotion ? 0 : 140),
          width: 52,
          height: 30,
          padding: const EdgeInsets.all(3),
          decoration: BoxDecoration(
            color: value ? neo.accent : neo.tickoff,
            borderRadius: BorderRadius.circular(15),
            border: neo.border(),
          ),
          alignment: value ? Alignment.centerRight : Alignment.centerLeft,
          child: Container(
            width: 21,
            height: 21,
            decoration: BoxDecoration(
              color: neo.card,
              shape: BoxShape.circle,
              border: neo.border(1.2),
            ),
          ),
        ),
      ),
    );
  }
}

class NeoProgressBar extends StatelessWidget {
  const NeoProgressBar({
    super.key,
    required this.value,
    this.height = 10,
    this.color,
  });

  /// 0..1
  final double value;
  final double height;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final neo = context.neo;
    return Container(
      height: height,
      decoration: BoxDecoration(
        color: neo.tickoff,
        borderRadius: BorderRadius.circular(height / 2),
        border: neo.border(1.2),
      ),
      clipBehavior: Clip.antiAlias,
      alignment: Alignment.centerLeft,
      child: FractionallySizedBox(
        widthFactor: value.clamp(0, 1),
        child: Container(color: color ?? neo.accent),
      ),
    );
  }
}

/// ✓ done / • active (accent) / empty waiting — used in pipeline stage lists.
class StatusDot extends StatelessWidget {
  const StatusDot({super.key, required this.state});

  /// 'done' | 'active' | 'waiting'
  final String state;

  @override
  Widget build(BuildContext context) {
    final neo = context.neo;
    final isDone = state == 'done';
    final isActive = state == 'active';
    return Container(
      width: 24,
      height: 24,
      decoration: BoxDecoration(
        color: isActive ? neo.accent : neo.card,
        shape: BoxShape.circle,
        border: neo.border(),
      ),
      alignment: Alignment.center,
      child: isDone
          ? Text('✓', style: neo.display(12, color: neo.ink))
          : isActive
              ? Container(
                  width: 6,
                  height: 6,
                  decoration:
                      BoxDecoration(color: neo.inv, shape: BoxShape.circle),
                )
              : null,
    );
  }
}
