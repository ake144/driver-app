import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/notification_controller.dart';
import '../models/notification_models.dart';

class NotificationService {
  static final NotificationService _instance = NotificationService._internal();

  factory NotificationService() => _instance;

  NotificationService._internal();

  late NotificationController _controller;

  Future<void> initialize() async {
    _controller = Get.find<NotificationController>();

    // TODO: Initialize Firebase Cloud Messaging
    // For now, this is a placeholder for FCM setup
    // You'll need to:
    // 1. Add firebase_messaging to pubspec.yaml
    // 2. Set up Firebase Console with your app
    // 3. Uncomment the code below

    /*
    final FirebaseMessaging messaging = FirebaseMessaging.instance;

    // Request permission
    NotificationSettings settings = await messaging.requestPermission(
      alert: true,
      announcement: false,
      badge: true,
      carryForward: true,
      critical: false,
      provisional: false,
      sound: true,
    );

    if (settings.authorizationStatus == AuthorizationStatus.authorized) {
      print('User granted permission');

      // Get FCM token and register it
      final token = await messaging.getToken();
      if (token != null) {
        _controller.registerFCMToken(token);
      }

      // Listen for token refresh
      messaging.onTokenRefresh.listen((token) {
        _controller.registerFCMToken(token);
      });

      // Handle foreground messages
      FirebaseMessaging.onMessage.listen((RemoteMessage message) {
        _handleForegroundMessage(message);
      });

      // Handle background messages
      FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
        _handleMessageTap(message);
      });

      // Handle notification opened from terminated state
      final initialMessage = await messaging.getInitialMessage();
      if (initialMessage != null) {
        _handleMessageTap(initialMessage);
      }
    }
    */
  }

  // ignore: unused_element
  void _handleForegroundMessage(dynamic message) {
    final notification = PushNotification(
      id: message.messageId ?? DateTime.now().millisecondsSinceEpoch.toString(),
      title: message.notification?.title ?? 'Notification',
      body: message.notification?.body ?? '',
      type: message.data['type'] ?? 'SYSTEM',
      orderId: message.data['orderId'],
      data: Map<String, dynamic>.from(message.data),
      isRead: false,
      createdAt: DateTime.now(),
    );

    // Show in-app notification
    _showInAppNotification(notification);

    // Refresh notifications list
    _controller.loadNotifications(refresh: true);
  }

  // ignore: unused_element
  void _handleMessageTap(dynamic message) {
    final orderId = message.data['orderId'];
    if (orderId != null) {
      Get.toNamed('/order-details', arguments: {'orderId': orderId});
    }
  }

  void _showInAppNotification(PushNotification notification) {
    Get.showSnackbar(
      GetSnackBar(
        title: notification.title,
        message: notification.body,
        backgroundColor: _getColorForType(notification.type),
        duration: const Duration(seconds: 4),
        isDismissible: true,
        mainButton: TextButton(
          onPressed: () {
            if (notification.orderId != null) {
              Get.toNamed('/order-details',
                  arguments: {'orderId': notification.orderId});
            }
            Get.back();
          },
          child: const Text('View', style: TextStyle(color: Colors.white)),
        ),
      ),
    );
  }

  Color _getColorForType(String type) {
    switch (type) {
      case 'ORDER_ASSIGNED':
        return Colors.blue;
      case 'PAYMENT_RECEIVED':
        return Colors.green;
      case 'ORDER_UPDATED':
        return Colors.orange;
      case 'SYSTEM':
        return Colors.red;
      case 'PROMOTION':
        return Colors.purple;
      default:
        return Colors.grey;
    }
  }
}
