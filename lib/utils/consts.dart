import 'package:flutter/foundation.dart';

class APIUrls {
  static String get baseUrl {
    if (kDebugMode) {
      return "http://192.168.29.63:3000/api";
    }
    return "https://finflow.divyanshulohani.xyz/api";
  }
}

class NotificationChannels {
  static String dailyChannelId = 'daily_notification_channel_id';
  static String weeklyChannelId = 'weekly_notification_channel_id';
}
