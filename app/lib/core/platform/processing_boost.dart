import 'package:flutter/services.dart';

/// Keeps the OS from slowing or sleeping the device while the pipeline runs
/// (foreground sessions this iteration). Native sides:
/// - Android: FLAG_KEEP_SCREEN_ON + setSustainedPerformanceMode(true)
/// - iOS: isIdleTimerDisabled + ProcessInfo activity + background task grace
class ProcessingBoost {
  static const _channel = MethodChannel('companion/processing_boost');

  /// Ref-counted: the scheduler and the user-facing keep-awake toggle can
  /// each hold the boost; native start/stop fire on 0↔1 transitions only.
  static int _holds = 0;

  static Future<void> start() async {
    if (_holds++ > 0) return;
    try {
      await _channel.invokeMethod<void>('start');
    } on MissingPluginException {
      // Desktop/test environments: no-op.
    } on PlatformException {
      // Best-effort — never let a boost failure break the pipeline.
    }
  }

  static Future<void> stop() async {
    if (_holds == 0 || --_holds > 0) return;
    try {
      await _channel.invokeMethod<void>('stop');
    } on MissingPluginException {
      // no-op
    } on PlatformException {
      // no-op
    }
  }
}
