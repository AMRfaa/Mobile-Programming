import 'package:flutter_local_notifications/flutter_local_notifications.dart';

class NotifService {
  static final _plugin = FlutterLocalNotificationsPlugin();

  static Future<void> init() async {
    await _plugin.initialize(
      settings: const InitializationSettings(
        android: AndroidInitializationSettings('@mipmap/ic_launcher'),
      ),
    );
  }

  // Wajib untuk Android 13 ke atas
  static Future<void> mintaIzin() async {
    await _plugin
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>()
        ?.requestNotificationsPermission();
  }

  static Future<void> tampil(String judul, String isi) async {
    await _plugin.show(
      id: DateTime.now().millisecondsSinceEpoch.remainder(100000),
      title: judul,
      body: isi,
      notificationDetails: const NotificationDetails(
        android: AndroidNotificationDetails(
          'belanja',
          'Daftar Belanja',
          importance: Importance.high,
          priority: Priority.high,
        ),
      ),
    );
  }
}
