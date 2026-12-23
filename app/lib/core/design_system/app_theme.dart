import 'package:flutter/material.dart';

import 'neo_tokens.dart';

ThemeData buildTheme({required Brightness brightness, required NeoAccent accent}) {
  final neo = brightness == Brightness.light
      ? NeoTokens.light(accent)
      : NeoTokens.dark(accent);
  final base = brightness == Brightness.light
      ? ThemeData.light(useMaterial3: true)
      : ThemeData.dark(useMaterial3: true);
  return base.copyWith(
    scaffoldBackgroundColor: neo.bg,
    colorScheme: base.colorScheme.copyWith(
      primary: neo.accent,
      surface: neo.bg,
      onSurface: neo.ink,
    ),
    splashFactory: NoSplash.splashFactory,
    highlightColor: Colors.transparent,
    textTheme: base.textTheme.apply(
      fontFamily: 'Geist',
      bodyColor: neo.ink,
      displayColor: neo.ink,
    ),
    extensions: [neo],
  );
}
