import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest_all.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;
import 'stage_reminders.dart';

/// [ReminderBackend] that uses the device's notification system.
///
/// Notifications are scheduled with the system, so they appear even when the
/// app is closed. They use inexact timing, which may be a few minutes late
/// but needs no special permission. A failure is logged and never thrown, so
/// the app works the same without notifications.
class LocalReminderBackend implements ReminderBackend {
  static const _channelId = 'stage_reminders';

  final _plugin = FlutterLocalNotificationsPlugin();
  final _taps = StreamController<String>.broadcast();
  Future<bool>? _ready;
  bool _askedPermission = false;

  @override
  Stream<String> get taps => _taps.stream;

  Future<bool> _init() => _ready ??= _initialize();

  Future<bool> _initialize() async {
    if (kIsWeb) return false;
    try {
      tz_data.initializeTimeZones();
      await _plugin.initialize(
        settings: const InitializationSettings(
          android: AndroidInitializationSettings('@drawable/ic_stat_reminder'),
          iOS: DarwinInitializationSettings(
            requestAlertPermission: false,
            requestSoundPermission: false,
            requestBadgePermission: false,
          ),
        ),
        onDidReceiveNotificationResponse: (response) {
          final payload = response.payload;
          if (payload != null) _taps.add(payload);
        },
      );
      return true;
    } on Exception catch (e) {
      debugPrint('Notifications are not available: $e');
      return false;
    }
  }

  /// Asks once per run, the first time a reminder is about to be scheduled.
  Future<void> _askPermission() async {
    if (_askedPermission) return;
    _askedPermission = true;
    await _plugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >()
        ?.requestNotificationsPermission();
    await _plugin
        .resolvePlatformSpecificImplementation<
          IOSFlutterLocalNotificationsPlugin
        >()
        ?.requestPermissions(alert: true, sound: true);
  }

  @override
  Future<void> schedule(ReminderRequest request) async {
    if (!await _init()) return;
    try {
      await _askPermission();
      await _plugin.zonedSchedule(
        id: request.id,
        title: request.title,
        body: request.body,
        payload: request.payload,
        scheduledDate: tz.TZDateTime.from(request.at, tz.UTC),
        notificationDetails: _details,
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      );
    } on Exception catch (e) {
      debugPrint('Could not schedule a reminder: $e');
    }
  }

  @override
  Future<void> cancel(int id) async {
    if (!await _init()) return;
    try {
      await _plugin.cancel(id: id);
    } on Exception catch (e) {
      debugPrint('Could not cancel a reminder: $e');
    }
  }

  @override
  Future<String?> launchPayload() async {
    if (!await _init()) return null;
    try {
      final details = await _plugin.getNotificationAppLaunchDetails();
      if (details?.didNotificationLaunchApp != true) return null;
      return details?.notificationResponse?.payload;
    } on Exception catch (e) {
      debugPrint('Could not read the launch notification: $e');
      return null;
    }
  }

  /// The lock screen hides the task title (private visibility).
  static const _details = NotificationDetails(
    android: AndroidNotificationDetails(
      _channelId,
      'Stage reminders',
      channelDescription:
          'Reminds you when a task has waited too long in one stage.',
      importance: Importance.high,
      priority: Priority.high,
      category: AndroidNotificationCategory.reminder,
      visibility: NotificationVisibility.private,
    ),
    iOS: DarwinNotificationDetails(),
  );
}
