import 'dart:io';

import 'package:flutter/foundation.dart' show debugPrint, kIsWeb;
import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Foreground-service keepalive (Android) + one-off event notifications
/// (both platforms) for the processing pipeline.
///
/// The keepalive is the hand-rolled ProcessingService (see
/// android/.../ProcessingService.kt, driven over a MethodChannel like
/// [ProcessingBoost]): it only raises the app process to foreground
/// importance — the pipeline itself runs in the MAIN isolate. Every call
/// is try/caught so tests and unsupported platforms degrade to no-ops.
class PipelineNotifications {
  static final FlutterLocalNotificationsPlugin _local =
      FlutterLocalNotificationsPlugin();

  static const _service = MethodChannel('companion/processing_service');

  static bool get _isAndroid => !kIsWeb && Platform.isAndroid;
  static bool get _isIos => !kIsWeb && Platform.isIOS;

  static const _kPermissionAsked = 'notifications.requested';

  /// Rolling id so multiple book notifications don't overwrite each other.
  /// Starts above the service's notification id (256) to keep the spaces
  /// disjoint.
  static int _nextEventId = 1000;

  static bool _serviceRunning = false;

  /// Work that needs the process alive; the service stops with the last one.
  static final _holders = <String>{};

  /// Call once from main() before runApp.
  static Future<void> init() async {
    try {
      await _local.initialize(
        settings: InitializationSettings(
          android: const AndroidInitializationSettings('@mipmap/ic_launcher'),
          iOS: const DarwinInitializationSettings(
            // Prompt is deferred to ensurePermission() (first Process tap).
            requestAlertPermission: false,
            requestBadgePermission: false,
            requestSoundPermission: false,
          ),
        ),
      );
    } on MissingPluginException {
      // Tests/desktop — no-op.
    } catch (e) {
      debugPrint('[notify] init failed: $e');
    }
  }

  /// One-time OS permission prompt, fired from a user action (Process tap)
  /// so it has context. Denial is respected silently.
  static Future<void> ensurePermission() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      if (prefs.getBool(_kPermissionAsked) ?? false) return;
      if (_isAndroid) {
        await _local
            .resolvePlatformSpecificImplementation<
                AndroidFlutterLocalNotificationsPlugin>()
            ?.requestNotificationsPermission();
      } else if (_isIos) {
        await _local
            .resolvePlatformSpecificImplementation<
                IOSFlutterLocalNotificationsPlugin>()
            ?.requestPermissions(alert: true, badge: true, sound: true);
      }
      await prefs.setBool(_kPermissionAsked, true);
    } on MissingPluginException {
      // no-op
    } catch (e) {
      debugPrint('[notify] permission request failed: $e');
    }
  }

  /// Raise the process to foreground importance while the pipeline drains.
  static Future<void> startKeepAlive(
      {String holder = 'pipeline', String text = 'Preparing…'}) async {
    _holders.add(holder);
    if (!_isAndroid || _serviceRunning) return;
    try {
      await _service.invokeMethod<void>('start', {'text': text});
      _serviceRunning = true;
    } on MissingPluginException {
      // no-op
    } catch (e) {
      debugPrint('[notify] keepalive start failed: $e');
    }
  }

  static Future<void> stopKeepAlive({String holder = 'pipeline'}) async {
    _holders.remove(holder);
    if (!_isAndroid || !_serviceRunning || _holders.isNotEmpty) return;
    _serviceRunning = false;
    try {
      await _service.invokeMethod<void>('stop');
    } on MissingPluginException {
      // no-op
    } catch (e) {
      debugPrint('[notify] keepalive stop failed: $e');
    }
  }

  /// Update the ongoing notification's text ("Transcribing Ch. 3").
  static Future<void> updateKeepAlive(String text) async {
    if (!_isAndroid || !_serviceRunning) return;
    try {
      await _service.invokeMethod<void>('update', {'text': text});
    } on MissingPluginException {
      // no-op
    } catch (e) {
      debugPrint('[notify] keepalive update failed: $e');
    }
  }

  static Future<void> showBookReady(String title) =>
      _showEvent('Finished processing', '$title is ready to explore.');

  static Future<void> showBookFailed(String title) => _showEvent(
      'Processing failed', '$title hit an error — open the queue to retry.');

  static Future<void> _showEvent(String title, String body) async {
    try {
      await _local.show(
        id: _nextEventId++,
        title: title,
        body: body,
        notificationDetails: const NotificationDetails(
          android: AndroidNotificationDetails(
            'companion_events',
            'Processing events',
            channelDescription: 'A book finished or failed processing',
            importance: Importance.high,
            priority: Priority.high,
          ),
          iOS: DarwinNotificationDetails(),
        ),
      );
    } on MissingPluginException {
      // no-op
    } catch (e) {
      debugPrint('[notify] show failed: $e');
    }
  }
}
