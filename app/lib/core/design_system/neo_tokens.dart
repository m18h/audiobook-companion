import 'package:flutter/material.dart';

/// A user-selectable accent. [base] is used for fills in both themes;
/// [darkText] replaces accent-colored *text* in dark mode for legibility.
class NeoAccent {
  const NeoAccent(this.name, this.base, this.darkText);

  final String name;
  final Color base;
  final Color darkText;

  static const all = <NeoAccent>[
    NeoAccent('Cobalt', Color(0xFF3B4FE0), Color(0xFF8D9BFF)),
    NeoAccent('Coral', Color(0xFFD9482B), Color(0xFFFF8A70)),
    NeoAccent('Jade', Color(0xFF17876A), Color(0xFF4FD1A8)),
    NeoAccent('Violet', Color(0xFF7446D8), Color(0xFFB49BFF)),
    NeoAccent('Plum', Color(0xFFA8326E), Color(0xFFF080B8)),
    NeoAccent('Pink', Color(0xFFD6338A), Color(0xFFFF8FC8)),
  ];

  static NeoAccent byName(String name) =>
      all.firstWhere((a) => a.name == name, orElse: () => all.first);
}

/// Design tokens for the neo-brutalist "inked sketchbook" system.
/// Feature code consumes these tokens only — never raw colors.
@immutable
class NeoTokens extends ThemeExtension<NeoTokens> {
  const NeoTokens({
    required this.bg,
    required this.ink,
    required this.muted,
    required this.card,
    required this.ph,
    required this.ph2,
    required this.dot,
    required this.dash,
    required this.tickoff,
    required this.inv,
    required this.accent,
    required this.accentText,
    required this.good,
    required this.danger,
  });

  final Color bg;
  final Color ink;
  final Color muted;
  final Color card;

  /// Paper tones for halftone art placeholders.
  final Color ph;
  final Color ph2;

  /// Halftone dot color.
  final Color dot;

  /// Dashed borders on sealed/locked cards.
  final Color dash;

  /// Un-played portion of progress tracks and waveform bars.
  final Color tickoff;

  /// Text/icon color on top of accent fills.
  final Color inv;

  final Color accent;

  /// Accent used *as text* (lighter variant in dark mode).
  final Color accentText;

  final Color good;
  final Color danger;

  static NeoTokens light(NeoAccent a) => NeoTokens(
        bg: const Color(0xFFF7F5F0),
        ink: const Color(0xFF17151C),
        muted: const Color(0xFF6B6676),
        card: const Color(0xFFFFFFFF),
        ph: const Color(0xFFE6E2D9),
        ph2: const Color(0xFFD6D2C8),
        dot: const Color(0x1A17151C),
        dash: const Color(0xFF9A95A3),
        tickoff: const Color(0xFFE3DFD6),
        inv: const Color(0xFFFFFFFF),
        accent: a.base,
        accentText: a.base,
        good: const Color(0xFF3FAE6A),
        danger: const Color(0xFFD2442A),
      );

  static NeoTokens dark(NeoAccent a) => NeoTokens(
        bg: const Color(0xFF16141B),
        ink: const Color(0xFFF2EFE9),
        muted: const Color(0xFFA6A1AE),
        card: const Color(0xFF211E27),
        ph: const Color(0xFF2A2731),
        ph2: const Color(0xFF322E3A),
        dot: const Color(0x14F2EFE9),
        dash: const Color(0xFF5D5866),
        tickoff: const Color(0xFF3A3641),
        inv: const Color(0xFF16141B),
        accent: a.base,
        accentText: a.darkText,
        good: const Color(0xFF3FAE6A),
        danger: const Color(0xFFFF7A5C),
      );

  // --- Typography -----------------------------------------------------------

  /// Display face (Fredoka): headings, titles, buttons, big numerals.
  TextStyle display(double size,
          {FontWeight weight = FontWeight.w600, Color? color, double? height}) =>
      TextStyle(
        fontFamily: 'Fredoka',
        fontSize: size,
        fontWeight: weight,
        color: color ?? ink,
        height: height,
      );

  /// Body face (Geist).
  TextStyle body(double size,
          {FontWeight weight = FontWeight.w400, Color? color, double? height}) =>
      TextStyle(
        fontFamily: 'Geist',
        fontSize: size,
        fontWeight: weight,
        color: color ?? ink,
        height: height,
      );

  /// Mono face (IBM Plex Mono): timestamps, CH. NN tags, captions, eyebrows.
  TextStyle mono(double size, {Color? color, double letterSpacing = 0.8}) =>
      TextStyle(
        fontFamily: 'IBMPlexMono',
        fontSize: size,
        fontWeight: FontWeight.w500,
        color: color ?? muted,
        letterSpacing: letterSpacing,
      );

  // --- Shadows / borders ----------------------------------------------------

  /// The hard offset shadow. Never blurred.
  List<BoxShadow> shadow([double offset = 2]) => [
        BoxShadow(color: ink, offset: Offset(offset, offset)),
      ];

  List<BoxShadow> shadowDown([double offset = 2]) => [
        BoxShadow(color: ink, offset: Offset(0, offset)),
      ];

  Border border([double width = 1.5]) => Border.all(color: ink, width: width);

  @override
  NeoTokens copyWith({Color? accent, Color? accentText}) => NeoTokens(
        bg: bg,
        ink: ink,
        muted: muted,
        card: card,
        ph: ph,
        ph2: ph2,
        dot: dot,
        dash: dash,
        tickoff: tickoff,
        inv: inv,
        accent: accent ?? this.accent,
        accentText: accentText ?? this.accentText,
        good: good,
        danger: danger,
      );

  @override
  NeoTokens lerp(NeoTokens? other, double t) {
    if (other == null) return this;
    Color c(Color a, Color b) => Color.lerp(a, b, t)!;
    return NeoTokens(
      bg: c(bg, other.bg),
      ink: c(ink, other.ink),
      muted: c(muted, other.muted),
      card: c(card, other.card),
      ph: c(ph, other.ph),
      ph2: c(ph2, other.ph2),
      dot: c(dot, other.dot),
      dash: c(dash, other.dash),
      tickoff: c(tickoff, other.tickoff),
      inv: c(inv, other.inv),
      accent: c(accent, other.accent),
      accentText: c(accentText, other.accentText),
      good: c(good, other.good),
      danger: c(danger, other.danger),
    );
  }
}

extension NeoTokensX on BuildContext {
  NeoTokens get neo => Theme.of(this).extension<NeoTokens>()!;
}
