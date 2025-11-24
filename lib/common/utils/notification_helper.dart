import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

class NotificationHelper {
  static final _plugin = FlutterLocalNotificationsPlugin();

  static Future<void> init() async {
    tz.initializeTimeZones();

    const android = AndroidInitializationSettings('@mipmap/ic_launcher');
    const ios = DarwinInitializationSettings();

    const settings = InitializationSettings(
      android: android,
      iOS: ios,
    );

    await _plugin.initialize(settings);
  }

  static Future<void> schedule({
    required int id,
    required String title,
    required DateTime date,
  }) async {
    await _plugin.zonedSchedule(
      id,
      "Pengingat Tugas",
      title,
      tz.TZDateTime.from(date, tz.local),
      const NotificationDetails(
        android: AndroidNotificationDetails(
          "todo_channel",
          "Todo Reminder",
          channelDescription: "Notifikasi pengingat tugas",
          importance: Importance.high,
          priority: Priority.high,
        ),
      ),
      uiLocalNotificationDateInterpretation:
          UILocalNotificationDateInterpretation.absoluteTime,
      // 🔥 PENTING: pakai yang ini, BUKAN allowWhileIdle
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
    );
  }
}
