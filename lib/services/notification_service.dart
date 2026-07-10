import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:timezone/data/latest_all.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

/// Version 3 — Local daily reminder notifications.
///
/// Platform setup required (one time):
///  • Android: in android/app/src/main/AndroidManifest.xml add
///      <uses-permission android:name="android.permission.POST_NOTIFICATIONS"/>
///    and make sure an app icon (@mipmap/ic_launcher) exists.
///  • iOS: no manifest changes needed; permission is requested in code.
class NotificationService {
  static final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();
  static const int _dailyId = 1001;
  static bool _ready = false;

  /// Safe to call multiple times; only runs the heavy setup once.
  static Future<void> init() async {
    if (_ready) return;
    // 1) Load the timezone database and point tz.local at the DEVICE zone.
    //    (Without this, tz.local is UTC and reminders fire at the wrong time.)
    tz_data.initializeTimeZones();
    try {
      final String localName = (await FlutterTimezone.getLocalTimezone().toString()) ?? 'UTC';
      tz.setLocalLocation(tz.getLocation(localName));
    } catch (_) {
      // If the device zone can't be resolved, tz.local stays UTC.
    }

    // 2) Initialise the plugin.
    const AndroidInitializationSettings android =
        AndroidInitializationSettings('@mipmap/ic_launcher');
    const DarwinInitializationSettings darwin = DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );
    const WindowsInitializationSettings windows = WindowsInitializationSettings(
      appName: 'Work Tracker', 
      appUserModelId: '1.0.0', 
      guid: '1.0.0',);
    await _plugin.initialize(
      settings: const InitializationSettings(
        android: android,
        iOS: darwin,
        macOS: darwin, // <-- required when running on macOS
        windows: windows,
      ),
    );

    // 3) Ask for runtime permission (Android 13+ and iOS).
    await _plugin
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>()
        ?.requestNotificationsPermission();
    await _plugin
        .resolvePlatformSpecificImplementation<
            IOSFlutterLocalNotificationsPlugin>()
        ?.requestPermissions(alert: true, badge: true, sound: true);
  await _plugin
        .resolvePlatformSpecificImplementation<
            MacOSFlutterLocalNotificationsPlugin>()
        ?.requestPermissions(alert: true, badge: true, sound: true);
    _ready = true;
  }

  /// Schedule (or reschedule) a reminder that repeats every day at [time].
  static Future<void> scheduleDailyReminder(TimeOfDay time) async {
    await init();
    await cancelDailyReminder();

    final tz.TZDateTime now = tz.TZDateTime.now(tz.local);
    tz.TZDateTime scheduled = tz.TZDateTime(
        tz.local, now.year, now.month, now.day, time.hour, time.minute);
    if (!scheduled.isAfter(now)) {
      scheduled = scheduled.add(const Duration(days: 1));
    }

    await _plugin.zonedSchedule(
      id: _dailyId,
      title: 'Log your shift',
      body: "Don't forget to record today's work hours.",
      scheduledDate: scheduled,
      notificationDetails: const NotificationDetails(
        android: AndroidNotificationDetails(
          'daily_reminder',
          'Daily reminders',
          channelDescription: 'Reminds you to log your work shift',
          importance: Importance.high,
          priority: Priority.high,
        ),
        iOS: DarwinNotificationDetails(),
      ),
      // Inexact mode does NOT require the SCHEDULE_EXACT_ALARM permission,
      // which prevents runtime crashes on Android 12+.
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      matchDateTimeComponents: DateTimeComponents.time, // repeat daily
    );
  }

  static Future<void> cancelDailyReminder() => _plugin.cancel(id: _dailyId);
}
