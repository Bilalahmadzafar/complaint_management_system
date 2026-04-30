import 'dart:developer' as developer;

import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

class NotificationService {
  static final FirebaseMessaging _messaging =
      FirebaseMessaging.instance;
  static final FlutterLocalNotificationsPlugin _local =
  FlutterLocalNotificationsPlugin();

  static const String _logName = 'NotificationService';

  static const AndroidNotificationChannel _channel =
  AndroidNotificationChannel(
    'cms_pro_channel',
    'CMS Pro Notifications',
    description: 'Complaint Management System notifications',
    importance: Importance.high,
  );

  // ── Initialize ────────────────────────────────────────────────
  static Future<void> initialize() async {
    try {
      // Request permissions (especially important for iOS)
      await _messaging.requestPermission(
        alert: true,
        badge: true,
        sound: true,
      );

      // Local notification setup
      const androidSettings =
      AndroidInitializationSettings('@mipmap/ic_launcher');
      const iosSettings = DarwinInitializationSettings();
      const initSettings = InitializationSettings(
        android: androidSettings,
        iOS: iosSettings,
      );

      await _local.initialize(initSettings);

      // Create notification channel (Android)
      final androidPlugin =
      _local.resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin>();

      await androidPlugin?.createNotificationChannel(_channel);

      // Foreground messages
      FirebaseMessaging.onMessage.listen(_handleForegroundMessage);

      // Notification tap (app opened from background)
      FirebaseMessaging.onMessageOpenedApp.listen((message) {
        developer.log(
          'Notification tapped',
          name: _logName,
          error: message.data,
        );
      });

      // Get token (DO NOT log actual token in production)
      final token = await _messaging.getToken();
      if (token != null) {
        developer.log('FCM initialized successfully', name: _logName);
      } else {
        developer.log('FCM token is null', name: _logName);
      }
    } catch (e) {
      developer.log(
        'Initialization failed',
        name: _logName,
        error: e,
      );
    }
  }

  // ── Handle Foreground Message ─────────────────────────────────
  static void _handleForegroundMessage(RemoteMessage message) {
    try {
      developer.log(
        'Foreground message received',
        name: _logName,
      );

      _showLocalNotification(message);
    } catch (e) {
      developer.log(
        'Error handling foreground message',
        name: _logName,
        error: e,
      );
    }
  }

  // ── Show Local Notification ───────────────────────────────────
  static void _showLocalNotification(RemoteMessage message) {
    try {
      final notification = message.notification;

      if (notification == null) {
        developer.log(
          'Notification payload was null',
          name: _logName,
        );
        return;
      }

      _local.show(
        notification.hashCode,
        notification.title,
        notification.body,
        NotificationDetails(
          android: AndroidNotificationDetails(
            _channel.id,
            _channel.name,
            channelDescription: _channel.description,
            importance: Importance.high,
            priority: Priority.high,
            icon: '@mipmap/ic_launcher',
          ),
        ),
      );
    } catch (e) {
      developer.log(
        'Error showing local notification',
        name: _logName,
        error: e,
      );
    }
  }

  // ── Get FCM Token ─────────────────────────────────────────────
  static Future<String?> getToken() async {
    try {
      return await _messaging.getToken();
    } catch (e) {
      developer.log(
        'Error getting FCM token',
        name: _logName,
        error: e,
      );
      return null;
    }
  }

  // ── Subscribe to Org Topic ────────────────────────────────────
  static Future<void> subscribeToOrg(String orgId) async {
    try {
      await _messaging.subscribeToTopic('org_$orgId');
      developer.log(
        'Subscribed to topic org_$orgId',
        name: _logName,
      );
    } catch (e) {
      developer.log(
        'Failed to subscribe to org_$orgId',
        name: _logName,
        error: e,
      );
    }
  }

  // ── Unsubscribe from Org Topic ────────────────────────────────
  static Future<void> unsubscribeFromOrg(String orgId) async {
    try {
      await _messaging.unsubscribeFromTopic('org_$orgId');
      developer.log(
        'Unsubscribed from topic org_$orgId',
        name: _logName,
      );
    } catch (e) {
      developer.log(
        'Failed to unsubscribe from org_$orgId',
        name: _logName,
        error: e,
      );
    }
  }
}