import 'package:flutter_local_notifications/flutter_local_notifications.dart';

class LocalNotificationService {
  static final FlutterLocalNotificationsPlugin _notificationsPlugin =
  FlutterLocalNotificationsPlugin();

  /// Initialize notifications
  static Future<void> initialize(
      Function(String?) onSelectNotification) async {
    const AndroidInitializationSettings androidSettings =
    AndroidInitializationSettings('@mipmap/ic_launcher');

    const InitializationSettings initializationSettings =
    InitializationSettings(android: androidSettings);

    // IMPORTANT: Use named parameter `initializationSettings`
    await _notificationsPlugin.initialize(
      settings: initializationSettings,
      onDidReceiveNotificationResponse: (NotificationResponse response) {
        onSelectNotification(response.payload);
      },
    );
  }

  /// Show a notification
  static Future<void> showNotification(String orderId) async {
    const AndroidNotificationDetails androidDetails =
    AndroidNotificationDetails(
      'order_channel', // channel id
      'Order Notifications', // channel name
      importance: Importance.max,
      priority: Priority.high,
    );

    const NotificationDetails notificationDetails =
    NotificationDetails(android: androidDetails);

    // IMPORTANT: Use named parameters for show()
    await _notificationsPlugin.show(
      id: 0,
      title: 'Order Successful 🎉',
      body: 'Tap to view your order',
      notificationDetails: notificationDetails,
      payload: orderId,
    );
  }
}
