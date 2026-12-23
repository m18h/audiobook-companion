// Derives the launcher-icon and splash PNGs from the high-resolution brand
// artwork in assets/brand/ (supplied by the designer — NOT painted in code,
// so the shipped pixels always match the source art exactly).
//
// Sources:
//   assets/brand/icon_fullbleed.png  1024px, full-bleed cobalt tile (iOS)
//   assets/brand/mark.png            1024px, bare mark on transparency
//   assets/brand/tile_light.png      1024px, rounded cream tile (light splash)
//   assets/brand/tile_dark.png       1024px, rounded dark tile (dark splash)
//   assets/brand/logo_{light,dark}.png  lockups (README/marketing only)
//
// Run explicitly (not part of the normal suite):
//   flutter test tool/generate_brand_assets.dart
// then:
//   dart run flutter_launcher_icons && dart run flutter_native_splash:create
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Future<ui.Image> _load(String path) async {
  final bytes = await File(path).readAsBytes();
  final codec = await ui.instantiateImageCodec(bytes);
  return (await codec.getNextFrame()).image;
}

/// Source image centered at [fraction] of a square [size] canvas,
/// optionally over a solid background.
Future<void> _composite({
  required String source,
  required String out,
  required int size,
  double fraction = 1,
  Color? background,
}) async {
  final image = await _load(source);
  final recorder = ui.PictureRecorder();
  final canvas = Canvas(recorder);
  final full = Size(size.toDouble(), size.toDouble());
  if (background != null) {
    canvas.drawRect(Offset.zero & full, Paint()..color = background);
  }
  final drawSize = size * fraction;
  final offset = (size - drawSize) / 2;
  canvas.drawImageRect(
    image,
    Rect.fromLTWH(0, 0, image.width.toDouble(), image.height.toDouble()),
    Rect.fromLTWH(offset, offset, drawSize, drawSize),
    Paint()..filterQuality = FilterQuality.high,
  );
  final rendered = await recorder.endRecording().toImage(size, size);
  final bytes = await rendered.toByteData(format: ui.ImageByteFormat.png);
  final file = File(out);
  await file.parent.create(recursive: true);
  await file.writeAsBytes(bytes!.buffer.asUint8List());
  debugPrint('wrote $out (${size}px from $source)');
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('generate brand assets', () async {
    // The adaptive foreground needs real transparency around the mark — a
    // baked-in background would ship as a visible box on launchers.
    final mark = await _load('assets/brand/mark.png');
    final pixels =
        await mark.toByteData(format: ui.ImageByteFormat.rawRgba);
    final cornerAlpha = pixels!.getUint8(3);
    expect(cornerAlpha, 0,
        reason: 'assets/brand/mark.png corner is not transparent '
            '(alpha $cornerAlpha) — adaptive icon would show a box');

    // iOS / legacy Android icon: the full-bleed tile as-is.
    await _composite(
      source: 'assets/brand/icon_fullbleed.png',
      out: 'assets/icon/icon.png',
      size: 1024,
    );

    // Android adaptive foreground: bare mark inside the ~66% safe zone
    // (background color lives in flutter_launcher_icons.yaml).
    await _composite(
      source: 'assets/brand/mark.png',
      out: 'assets/icon/icon_adaptive_foreground.png',
      size: 1024,
      fraction: 0.52,
    );

    // Splash tiles (light/dark). flutter_native_splash treats these as 4x,
    // so 512px shows as a 128dp tile.
    await _composite(
      source: 'assets/brand/tile_light.png',
      out: 'assets/splash/splash_mark.png',
      size: 512,
    );
    await _composite(
      source: 'assets/brand/tile_dark.png',
      out: 'assets/splash/splash_mark_dark.png',
      size: 512,
    );

    // Android 12+ splash: system shows the image inside a centered circular
    // mask (768px of an 1152px canvas) — keep the tile well inside.
    await _composite(
      source: 'assets/brand/tile_light.png',
      out: 'assets/splash/splash_android12.png',
      size: 1152,
      fraction: 0.42,
    );
    await _composite(
      source: 'assets/brand/tile_dark.png',
      out: 'assets/splash/splash_android12_dark.png',
      size: 1152,
      fraction: 0.42,
    );
  });
}
