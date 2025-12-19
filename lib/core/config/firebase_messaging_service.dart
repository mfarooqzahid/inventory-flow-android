import 'dart:developer';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:inventory_flow/core/logger/logger.dart';
import 'package:inventory_flow/di/get_it.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class FirebaseMessagingService {
  final FirebaseMessaging _firebaseMessaging = FirebaseMessaging.instance;
  final FlutterLocalNotificationsPlugin _flutterLocalNotificationsPlugin =
      FlutterLocalNotificationsPlugin();

  static const String _channelId = 'high_importance_channel';
  static const String _channelName = 'High Importance Notifications';

  Future<void> initNotifications() async {
    // Request notification permissions
    NotificationSettings settings = await _firebaseMessaging.requestPermission(
      alert: true,
      badge: true,
      sound: true,
      carPlay: false,
      criticalAlert: false,
      provisional: false,
      announcement: false,
    );

    if (settings.authorizationStatus == AuthorizationStatus.authorized) {
      Logger.log('User granted permission');

      // Initialize local notifications
      await _initializeLocalNotifications();

      // Create notification channel for Android
      await _createNotificationChannel();

      // Setup message handlers
      _setupMessageHandlers();

      // Get and save initial FCM token
      await _getAndSaveToken();

      // Listen for token refresh
      await _setupTokenRefreshListener();
    } else if (settings.authorizationStatus ==
        AuthorizationStatus.provisional) {
      Logger.log('User granted provisional permission');
    } else {
      Logger.log('User declined or has not accepted permission');
    }
  }

  Future<void> _initializeLocalNotifications() async {
    const AndroidInitializationSettings androidInitializationSettings =
        AndroidInitializationSettings('@mipmap/ic_launcher');

    const DarwinInitializationSettings iOSInitializationSettings =
        DarwinInitializationSettings(
      requestAlertPermission: false, // Already requested above
      requestBadgePermission: false,
      requestSoundPermission: false,
    );

    const InitializationSettings initializationSettings =
        InitializationSettings(
      android: androidInitializationSettings,
      iOS: iOSInitializationSettings,
    );

    await _flutterLocalNotificationsPlugin.initialize(
      initializationSettings,
      onDidReceiveNotificationResponse: (NotificationResponse details) {
        _handleNotificationTap(details);
      },
    );
  }

  Future<void> _createNotificationChannel() async {
    const AndroidNotificationChannel channel = AndroidNotificationChannel(
      _channelId,
      _channelName,
      description: 'This channel is used for important notifications.',
      importance: Importance.high,
      playSound: true,
    );

    await _flutterLocalNotificationsPlugin
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>()
        ?.createNotificationChannel(channel);
  }

  void _setupMessageHandlers() {
    // Handle ALL messages (foreground, background, terminated) with local notifications
    FirebaseMessaging.onMessage.listen((RemoteMessage message) {
      Logger.log('Received foreground message: ${message.messageId}');
      _showLocalNotification(message);
    });

    // Handle background messages - show local notification here too
    FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);

    // Handle notification tap when app is in background or terminated
    FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
      Logger.log('App opened from notification: ${message.messageId}');
      _handleMessageOpenedApp(message);
    });

    // Handle notification tap when app is terminated
    _handleInitialMessage();
  }

  Future<void> _handleInitialMessage() async {
    RemoteMessage? initialMessage =
        await _firebaseMessaging.getInitialMessage();
    if (initialMessage != null) {
      Logger.log(
          'App opened from terminated state: ${initialMessage.messageId}');
      _handleMessageOpenedApp(initialMessage);
    }
  }

  Future<void> _getAndSaveToken() async {
    try {
      String? token = await _firebaseMessaging.getToken();
      if (token != null) {
        Logger.log('FCM Token: $token');
        await _saveTokenToDatabase(token);
      }
    } catch (e) {
      Logger.log("Error getting FCM token: ${e.toString()}");
    }
  }

  Future<void> _setupTokenRefreshListener() async {
    _firebaseMessaging.onTokenRefresh.listen((String newToken) async {
      Logger.log('FCM Token refreshed: $newToken');
      await _saveTokenToDatabase(newToken);
    });
  }

  Future<void> _saveTokenToDatabase(String token) async {
    try {
      final user = getIt<SupabaseClient>().auth.currentUser;
      if (user != null) {
        await getIt<SupabaseClient>()
            .from('users')
            .update({"device_fcm_token": token}).eq('id', user.id);
        Logger.log('FCM token saved to database');
      }
    } catch (e) {
      Logger.log("Error saving FCM token to database: ${e.toString()}");
    }
  }

  Future<void> _showLocalNotification(RemoteMessage message) async {
    // Use message ID as notification ID to prevent duplicates
    final int notificationId = message.messageId.hashCode;

    const AndroidNotificationDetails androidDetails =
        AndroidNotificationDetails(
      _channelId,
      _channelName,
      importance: Importance.high,
      priority: Priority.high,
      showWhen: true,
      icon: '@mipmap/ic_launcher',
    );

    const DarwinNotificationDetails iOSDetails = DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
    );

    const NotificationDetails notificationDetails = NotificationDetails(
      android: androidDetails,
      iOS: iOSDetails,
    );

    await _flutterLocalNotificationsPlugin.show(
      notificationId,
      message.notification?.title ?? message.data['title'] ?? 'New Message',
      message.notification?.body ??
          message.data['body'] ??
          'You have a new message',
      notificationDetails,
      payload: message.data.toString(),
    );
  }

  void _handleNotificationTap(NotificationResponse details) {
    Logger.log('Notification tapped: ${details.payload}');
    // Add your navigation logic here
  }

  void _handleMessageOpenedApp(RemoteMessage message) {
    Logger.log('Message opened app: ${message.data}');
    // Add your navigation logic here based on message data
  }

  // Get current FCM token
  Future<String?> getToken() async {
    try {
      return await _firebaseMessaging.getToken();
    } catch (e) {
      Logger.log("Error getting token: ${e.toString()}");
      return null;
    }
  }

  // Subscribe to a topic
  Future<void> subscribeToTopic(String topic) async {
    try {
      await _firebaseMessaging.subscribeToTopic(topic);
      Logger.log('Subscribed to topic: $topic');
    } catch (e) {
      Logger.log("Error subscribing to topic: ${e.toString()}");
    }
  }

  // Unsubscribe from a topic
  Future<void> unsubscribeFromTopic(String topic) async {
    try {
      await _firebaseMessaging.unsubscribeFromTopic(topic);
      Logger.log('Unsubscribed from topic: $topic');
    } catch (e) {
      Logger.log("Error unsubscribing from topic: ${e.toString()}");
    }
  }

  // Clear all notifications
  Future<void> clearAllNotifications() async {
    await _flutterLocalNotificationsPlugin.cancelAll();
  }

  // Clear specific notification
  Future<void> clearNotification(int id) async {
    await _flutterLocalNotificationsPlugin.cancel(id);
  }
}

// Background message handler - also show local notification
@pragma('vm:entry-point')
Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  await Firebase.initializeApp();
  log("Handling a background message: ${message.messageId}");
}
