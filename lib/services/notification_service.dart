import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;

import '../utils/consts.dart';

class NotificationService {
  final FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin =
      FlutterLocalNotificationsPlugin();

  Future<void> init() async {
    await flutterLocalNotificationsPlugin.initialize(
      const InitializationSettings(
        android: AndroidInitializationSettings('@mipmap/launcher_icon'),
      ),
    );
    // Ask for notification permission
    await flutterLocalNotificationsPlugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >()
        ?.requestNotificationsPermission();
  }

  Future<void> scheduleDailyNotification() async {
    await flutterLocalNotificationsPlugin.zonedSchedule(
      0,
      'Did you track your expenses today?',
      'Tap to open Fin Flow and record your transactions.',
      _nextInstanceOfTenPM(),
      NotificationDetails(
        android: AndroidNotificationDetails(
          NotificationChannels.dailyChannelId,
          'Daily Notifications',
          channelDescription: 'Daily reminders to track expenses',
        ),
      ),
      matchDateTimeComponents: DateTimeComponents.time,
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
    );
  }

  Future<void> sendTestNotification() async {
    await flutterLocalNotificationsPlugin.show(
      1,
      "Test Notification",
      "This is a test notification",
      NotificationDetails(
        android: AndroidNotificationDetails(
          "test_channel_id",
          "Test Channel",
          channelDescription: "Test Notification Channel",
          importance: Importance.max,
          priority: Priority.high,
          color: Colors.blue,
        ),
      ),
    );
  }

  tz.TZDateTime _nextInstanceOfTenPM() {
    final tz.TZDateTime now = tz.TZDateTime.now(tz.local);
    tz.TZDateTime scheduledDate = tz.TZDateTime(
      tz.local,
      now.year,
      now.month,
      now.day,
      22,
    );
    if (scheduledDate.isBefore(now)) {
      scheduledDate = scheduledDate.add(const Duration(days: 1));
    }
    return scheduledDate;
  }
}
