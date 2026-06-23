import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';

import 'local_notification_service.dart';

final _localNotifications = LocalNotificationService();

@pragma('vm:entry-point')
Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  await _localNotifications.initialize();
  final notification = message.notification;
  if (notification != null) {
    _localNotifications.showNotification(
      id: message.messageId?.hashCode ?? DateTime.now().millisecondsSinceEpoch,
      title: notification.title ?? '',
      body: notification.body ?? '',
    );
  }
}

class FCMService {
  final FirebaseMessaging _messaging;
  final FirebaseFirestore _firestore;
  bool _initialized = false;
  String? _currentUserId;

  FCMService({
    FirebaseMessaging? messaging,
    FirebaseFirestore? firestore,
  })  : _messaging = messaging ?? FirebaseMessaging.instance,
        _firestore = firestore ?? FirebaseFirestore.instance;

  Future<void> initialize(String userId) async {
    if (_initialized && _currentUserId == userId) return;
    _currentUserId = userId;

    NotificationSettings settings = await _messaging.requestPermission(
      alert: true,
      badge: true,
      sound: true,
      provisional: false,
    );

    if (settings.authorizationStatus == AuthorizationStatus.denied) {
      debugPrint('FCM permission denied');
      return;
    }

    FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);

    final token = await _messaging.getToken();
    if (token != null) {
      await _saveToken(userId, token);
    }

    _messaging.onTokenRefresh.listen((token) {
      _saveToken(userId, token);
    });

    FirebaseMessaging.onMessage.listen(_handleForegroundMessage);

    FirebaseMessaging.onMessageOpenedApp.listen(_handleNotificationTap);

    _initialized = true;
  }

  Future<void> _saveToken(String userId, String token) async {
    try {
      await _firestore.collection('users').doc(userId).set(
        {'fcmToken': token, 'updatedAt': DateTime.now().toIso8601String()},
        SetOptions(merge: true),
      );
    } catch (_) {}
  }

  void _handleForegroundMessage(RemoteMessage message) async {
    if (_localNotifications.isInitialized) return;
    await _localNotifications.initialize();
    final notification = message.notification;
    if (notification != null) {
      _localNotifications.showNotification(
        id: message.messageId?.hashCode ??
            DateTime.now().millisecondsSinceEpoch,
        title: notification.title ?? '',
        body: notification.body ?? '',
      );
    }
  }

  void _handleNotificationTap(RemoteMessage message) {
    debugPrint('Notification tapped: ${message.data}');
  }
}
