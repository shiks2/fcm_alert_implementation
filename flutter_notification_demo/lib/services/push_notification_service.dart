import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'dart:async';
import 'package:flutter/foundation.dart'; // For kIsWeb

class PushNotificationService {
  static final PushNotificationService _instance =
      PushNotificationService._internal();

  factory PushNotificationService() {
    return _instance;
  }

  PushNotificationService._internal();
  final FirebaseMessaging _fcm = FirebaseMessaging.instance;
  // Use 10.0.2.2 for Android Emulator, localhost for iOS/Web, or your machine IP for physical device
  // NOTE: For Web, localhost is fine. for Emulator 10.0.2.2.
  // The user script suggests using localhost:5000 in general, but 10.0.2.2 for emulator.
  // We can try to detect or just use a variable.
  // Replace with your computer's local IP address for physical device testing
  // e.g., 'http://192.168.1.5:5000'
  String get backendUrl {
    if (kIsWeb) return 'http://localhost:5000';
    // For Android Emulator
    // return 'http://10.0.2.2:5000';
    // For Physical Device, use your computer's IP:
    //return 'http://192.168.11.135:5000';
    return 'https://6dd5-2405-201-2020-61-b417-2aa6-2609-cd0f.ngrok-free.app';
  }

  final FlutterLocalNotificationsPlugin _localNotifications =
      FlutterLocalNotificationsPlugin();

  final AndroidNotificationChannel _androidChannel =
      const AndroidNotificationChannel(
        'high_importance_channel', // id
        'High Importance Notifications', // title
        description:
            'This channel is used for important notifications.', // description
        importance: Importance.max,
      );

  Future<void> initialize(String userId) async {
    // Initialize Local Notifications
    const AndroidInitializationSettings initializationSettingsAndroid =
        AndroidInitializationSettings('@mipmap/ic_launcher');
    const InitializationSettings initializationSettings =
        InitializationSettings(android: initializationSettingsAndroid);
    await _localNotifications.initialize(
      settings: initializationSettings,
      onDidReceiveNotificationResponse: (details) {
        // Handle notification tap
      },
    );

    // Create Android Channel
    await _localNotifications
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >()
        ?.createNotificationChannel(_androidChannel);

    // Request permission
    NotificationSettings settings = await _fcm.requestPermission(
      alert: true,
      badge: true,
      sound: true,
    );

    if (settings.authorizationStatus == AuthorizationStatus.authorized) {
      debugPrint('User granted permission');

      // Get the token
      // For web, we might need a VAPID key in getToken(vapidKey: "...") if not using default
      String? token;
      try {
        token = await _fcm.getToken();
      } catch (e) {
        debugPrint('Error getting FCM token: $e');
      }

      if (token != null) {
        debugPrint('FCM Token: $token');
        await _sendTokenToBackend(userId, token);
      }

      // Listen for token updates
      _fcm.onTokenRefresh.listen((newToken) {
        _sendTokenToBackend(userId, newToken);
      });

      // Handle foreground messages
      FirebaseMessaging.onMessage.listen((RemoteMessage message) {
        debugPrint('Got a message whilst in the foreground!');
        debugPrint('Message data: ${message.data}');
        if (message.notification != null) {
          debugPrint(
            'Message also contained a notification: ${message.notification}',
          );
          debugPrint('Adding message to stream: ${message.messageId}');
          _messageStreamController.add(message);

          try {
            onMessageReceived?.call(message);
          } catch (e) {
            debugPrint('Error in onMessageReceived callback: $e');
          }

          // Show Local Notification
          RemoteNotification? notification = message.notification;
          AndroidNotification? android = message.notification?.android;

          if (notification != null && android != null && !kIsWeb) {
            _localNotifications.show(
              id: notification.hashCode,
              title: notification.title,
              body: notification.body,
              notificationDetails: NotificationDetails(
                android: AndroidNotificationDetails(
                  _androidChannel.id,
                  _androidChannel.name,
                  channelDescription: _androidChannel.description,
                  icon: android.smallIcon,
                  priority: Priority.high,
                  importance: Importance.max,
                  enableVibration: true,
                  //sound: const RawResourceAndroidNotificationSound('alert_sound'),
                  playSound: true,
                ),
              ),
            );
          }
        }
      });
    } else {
      debugPrint('User declined or has not accepted permission');
    }
  }

  // Callback for UI to listen to
  Function(RemoteMessage)? onMessageReceived;

  // Static stream controller for app-wide listening
  static final StreamController<RemoteMessage> _messageStreamController =
      StreamController.broadcast();
  static Stream<RemoteMessage> get messageStream =>
      _messageStreamController.stream;

  // Method to manually show a notification (e.g., from background sync)
  Future<void> showLocalNotification({
    required int id,
    required String title,
    required String body,
    String? payload,
  }) async {
    if (kIsWeb)
      return; // Local notifications might not be needed/supported this way on web

    await _localNotifications.show(
      id: id,
      title: title,
      body: body,
      notificationDetails: NotificationDetails(
        android: AndroidNotificationDetails(
          _androidChannel.id,
          _androidChannel.name,
          channelDescription: _androidChannel.description,
          icon: '@mipmap/ic_launcher', // Ensure this icon exists
          priority: Priority.high,
          importance: Importance.max,
          enableVibration: true,
          playSound: true,
        ),
      ),
      payload: payload,
    );
  }

  Future<void> _sendTokenToBackend(String userId, String token) async {
    try {
      final response = await http.put(
        Uri.parse('$backendUrl/users/$userId'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'fcmToken': token}),
      );

      if (response.statusCode == 200) {
        debugPrint('FCM Token updated on backend successfully');
      } else {
        debugPrint('Failed to update FCM Token: ${response.body}');
      }
    } catch (e) {
      debugPrint('Error updating FCM Token: $e');
    }
  }

  Future<void> subscribeToTopic(String topic) async {
    await _fcm.subscribeToTopic(topic);
    debugPrint('Subscribed to topic: $topic');
  }

  Future<void> unsubscribeFromTopic(String topic) async {
    await _fcm.unsubscribeFromTopic(topic);
    debugPrint('Unsubscribed from topic: $topic');
  }
}
