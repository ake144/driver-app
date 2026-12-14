import 'package:flutter/material.dart';

class PushNotification {
  final String id;
  final String title;
  final String body;
  final String type; // ORDER_ASSIGNED, PAYMENT_RECEIVED, ORDER_UPDATED, SYSTEM, PROMOTION
  final String? orderId;
  final Map<String, dynamic>? data;
  final bool isRead;
  final DateTime createdAt;
  final DateTime? readAt;

  PushNotification({
    required this.id,
    required this.title,
    required this.body,
    required this.type,
    this.orderId,
    this.data,
    required this.isRead,
    required this.createdAt,
    this.readAt,
  });

  String get typeLabel {
    switch (type) {
      case 'ORDER_ASSIGNED':
        return 'New Order';
      case 'PAYMENT_RECEIVED':
        return 'Payment Received';
      case 'ORDER_UPDATED':
        return 'Order Updated';
      case 'SYSTEM':
        return 'System Alert';
      case 'PROMOTION':
        return 'Promotion';
      default:
        return type;
    }
  }

  IconData get typeIcon {
    switch (type) {
      case 'ORDER_ASSIGNED':
        return Icons.shopping_bag;
      case 'PAYMENT_RECEIVED':
        return Icons.attach_money;
      case 'ORDER_UPDATED':
        return Icons.info;
      case 'SYSTEM':
        return Icons.warning;
      case 'PROMOTION':
        return Icons.local_offer;
      default:
        return Icons.notifications;
    }
  }

  factory PushNotification.fromJson(Map<String, dynamic> json) {
    return PushNotification(
      id: json['id'] ?? '',
      title: json['title'] ?? '',
      body: json['body'] ?? '',
      type: json['type'] ?? 'SYSTEM',
      orderId: json['orderId'],
      data: json['data'] as Map<String, dynamic>?,
      isRead: json['isRead'] ?? false,
      createdAt: DateTime.parse(json['createdAt'] ?? DateTime.now().toIso8601String()),
      readAt: json['readAt'] != null ? DateTime.parse(json['readAt']) : null,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'body': body,
    'type': type,
    'orderId': orderId,
    'data': data,
    'isRead': isRead,
    'createdAt': createdAt.toIso8601String(),
  };
}

class NotificationSettings {
  final bool orderNotifications;
  final bool paymentNotifications;
  final bool promotionalNotifications;
  final bool soundEnabled;
  final bool vibrationEnabled;
  final String? fcmToken;
  final DateTime? lastTokenUpdate;

  NotificationSettings({
    required this.orderNotifications,
    required this.paymentNotifications,
    required this.promotionalNotifications,
    required this.soundEnabled,
    required this.vibrationEnabled,
    this.fcmToken,
    this.lastTokenUpdate,
  });

  factory NotificationSettings.defaultSettings() {
    return NotificationSettings(
      orderNotifications: true,
      paymentNotifications: true,
      promotionalNotifications: false,
      soundEnabled: true,
      vibrationEnabled: true,
    );
  }

  Map<String, dynamic> toJson() => {
    'orderNotifications': orderNotifications,
    'paymentNotifications': paymentNotifications,
    'promotionalNotifications': promotionalNotifications,
    'soundEnabled': soundEnabled,
    'vibrationEnabled': vibrationEnabled,
  };

  factory NotificationSettings.fromJson(Map<String, dynamic> json) {
    return NotificationSettings(
      orderNotifications: json['orderNotifications'] ?? true,
      paymentNotifications: json['paymentNotifications'] ?? true,
      promotionalNotifications: json['promotionalNotifications'] ?? false,
      soundEnabled: json['soundEnabled'] ?? true,
      vibrationEnabled: json['vibrationEnabled'] ?? true,
      fcmToken: json['fcmToken'],
      lastTokenUpdate: json['lastTokenUpdate'] != null
          ? DateTime.parse(json['lastTokenUpdate'])
          : null,
    );
  }
}

class NotificationStats {
  final int unreadCount;
  final int totalCount;
  final DateTime lastNotificationTime;

  NotificationStats({
    required this.unreadCount,
    required this.totalCount,
    required this.lastNotificationTime,
  });

  factory NotificationStats.fromJson(Map<String, dynamic> json) {
    return NotificationStats(
      unreadCount: json['unreadCount'] ?? 0,
      totalCount: json['totalCount'] ?? 0,
      lastNotificationTime: DateTime.parse(
        json['lastNotificationTime'] ?? DateTime.now().toIso8601String(),
      ),
    );
  }
}
