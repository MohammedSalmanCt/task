import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_stripe/flutter_stripe.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:task/features/home/screen/splash.dart';

import 'features/home/screen/home.dart';
import 'features/home/screen/login.dart';
import 'features/home/screen/notification_screen.dart';
import 'firebase_options.dart';

// Navigator Key
final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

// Local Notification Service
class LocalNotificationService {
  static final FlutterLocalNotificationsPlugin _notificationsPlugin =
  FlutterLocalNotificationsPlugin();

  static Future<void> initialize(Function(String?) onSelectNotification) async {
    const AndroidInitializationSettings androidSettings =
    AndroidInitializationSettings('@mipmap/ic_launcher');

    const InitializationSettings initializationSettings =
    InitializationSettings(android: androidSettings);

    // Initialize
    await _notificationsPlugin.initialize(
      settings: initializationSettings,
      onDidReceiveNotificationResponse: (NotificationResponse response) {
        onSelectNotification(response.payload);
      },
    );

    // Android 13+ permission
    await _notificationsPlugin
        .resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>()
        ?.requestNotificationsPermission();
  }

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

    await _notificationsPlugin.show(
      id: 0,
      title: 'Order Successful 🎉',
      body: 'Tap to view your order',
      notificationDetails: notificationDetails,
      payload: orderId,
    );
  }
}

@pragma('vm:entry-point')
Future<void> _firebaseMessagingBackgroundHandler(message) async {
  await Firebase.initializeApp();
  // Background logic (optional)
}

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Stripe Setup
  Stripe.publishableKey =
  "pk_live_51SsKzQ7RDRuRDOEGcwar68pZVJFoiLtfpK2ZR1moAKRN0lowskl7QIQBd9lQZx1pWM95dWVq0NrISXnx9y4asi4800GjuczKh4";
  await Stripe.instance.applySettings();

  // Firebase
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  // Local Notification init
  await LocalNotificationService.initialize((payload) async {
    if (payload != null) {
      try {
        // Fetch order document by ID
        final docSnapshot = await   FirebaseFirestore.instance.collection('order').doc(payload).get();

        if (docSnapshot.exists) {
          final data = docSnapshot.data()!;

          // Extract items and other info
          List<Map<String, dynamic>> items = List<Map<String, dynamic>>.from(data['items']);
          int totalAmount = data['totalAmount'];
          String paymentMethod = data['paymentMethod'];

          // Navigate to full OrderViewScreen
          navigatorKey.currentState?.push(
            MaterialPageRoute(
              builder: (_) => OrderViewScreen(
                orderId: payload,
                items: items,
                totalAmount: totalAmount,
                paymentMethod: paymentMethod,
              ),
            ),
          );
        } else {
          print("Order not found for ID: $payload");
        }
      } catch (e) {
        print("Error fetching order: $e");
      }
    }
  });


  runApp(ProviderScope(child: MyApp()));
}

class MyApp extends StatefulWidget {
  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      navigatorKey: navigatorKey,
      home: SplashScreen()
    );
  }
}


