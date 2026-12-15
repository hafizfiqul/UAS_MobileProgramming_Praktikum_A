import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

class AppNotificationItem {
  final String title;
  final String body;
  final String time;

  AppNotificationItem({
    required this.title,
    required this.body,
    required this.time,
  });
}

class NotificationService {
  static final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();

  static final ValueNotifier<List<AppNotificationItem>> historyNotifier =
      ValueNotifier<List<AppNotificationItem>>([]);

  static Future<void> init() async {
    const AndroidInitializationSettings androidSettings =
        AndroidInitializationSettings('@mipmap/ic_launcher');

    const InitializationSettings initSettings =
        InitializationSettings(android: androidSettings);

    // Menggunakan named parameter 'settings' sesuai versi terbaru
    await _plugin.initialize(initSettings);

    // Meminta izin notifikasi pada Android 13+
    await _plugin
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>()
        ?.requestNotificationsPermission();
  }

  static Future<void> showNotification({
    required String title,
    required String body,
  }) async {
    const AndroidNotificationDetails androidDetails =
        AndroidNotificationDetails(
      'cinecatalog_channel_id',
      'Notifikasi CineCatalog',
      channelDescription: 'Pengingat jadwal nonton dan rekomendasi film',
      importance: Importance.max,
      priority: Priority.high,
      icon: '@mipmap/ic_launcher',
    );

    const NotificationDetails details =
        NotificationDetails(android: androidDetails);

    final int notifId = DateTime.now().millisecondsSinceEpoch ~/ 1000;

    // Menggunakan named parameters sesuai versi terbaru
    await _plugin.show(
      notifId,
      title,
      body,
      details,
    );

    final now = DateTime.now();
    final formattedTime =
        '${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')} WIB';

    final updated = List<AppNotificationItem>.from(historyNotifier.value)
      ..insert(
        0,
        AppNotificationItem(title: title, body: body, time: formattedTime),
      );
    historyNotifier.value = updated;
  }

  static void clearHistory() {
    historyNotifier.value = [];
  }
}