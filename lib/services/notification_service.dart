import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:firebase_messaging/firebase_messaging.dart';

/// Shows push notifications when app is foreground.
/// On web, FCM needs service worker setup; this class focuses on mobile
/// and safely no-ops on web.
class NotificationService {
  NotificationService._();
  static final instance = NotificationService._();

  final _fcm = FirebaseMessaging.instance;
  final _local = FlutterLocalNotificationsPlugin();

  Future<void> init() async {
    // Permissions (Android 13+ & iOS)
    await _fcm.requestPermission();

    // Local notifications (Android)
    const androidInit = AndroidInitializationSettings('@mipmap/ic_launcher');
    const initSettings = InitializationSettings(android: androidInit);
    await _local.initialize(initSettings);

    // Foreground messages -> show local notification
    FirebaseMessaging.onMessage.listen((message) {
      final n = message.notification;
      final android = message.notification?.android;
      if (n != null && android != null && !kIsWeb) {
        _local.show(
          n.hashCode,
          n.title,
          n.body,
          const NotificationDetails(
            android: AndroidNotificationDetails(
              'high_importance_channel',
              'High Importance',
              importance: Importance.max,
              priority: Priority.high,
            ),
          ),
        );
      }
    });
  }

  Future<String?> getToken() => _fcm.getToken();
}
