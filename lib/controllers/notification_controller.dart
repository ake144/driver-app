import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../models/notification_models.dart';
import '../repositories/notification_repository.dart';

class NotificationController extends GetxController {
  final NotificationRepository _repository = NotificationRepository();

  // Observables
  var notifications = <PushNotification>[].obs;
  var unreadNotifications = <PushNotification>[].obs;
  var notificationSettings = Rx<NotificationSettings?>(null);
  var notificationStats = Rx<NotificationStats?>(null);
  var isLoading = false.obs;
  var isSyncing = false.obs;
  var errorMessage = Rx<String?>(null);

  // Pagination
  var currentPage = 1.obs;
  var pageSize = 20.obs;
  var hasMoreNotifications = true.obs;
  var selectedType = Rx<String?>(null);

  @override
  void onInit() {
    super.onInit();
    // loadNotifications();
    // loadNotificationSettings();
    // loadNotificationStats();
    // Note: These endpoints don't exist on backend yet
    // Notifications will be received via FCM instead
  }

  // Load notifications with pagination
  Future<void> loadNotifications({bool refresh = false}) async {
    try {
      if (refresh) {
        currentPage.value = 1;
        notifications.clear();
        hasMoreNotifications.value = true;
      }

      isLoading.value = true;
      errorMessage.value = null;

      final newNotifications = await _repository.getNotifications(
        page: currentPage.value,
        limit: pageSize.value,
        type: selectedType.value,
      );

      if (newNotifications.isEmpty) {
        hasMoreNotifications.value = false;
      } else {
        if (refresh) {
          notifications.assignAll(newNotifications);
        } else {
          notifications.addAll(newNotifications);
        }
        currentPage.value++;
      }

      updateUnreadCount();
    } catch (e) {
      errorMessage.value = e.toString().replaceFirst('Exception: ', '');
      Get.showSnackbar(GetSnackBar(
        message: 'Failed to load notifications',
        backgroundColor: Colors.red,
        duration: const Duration(seconds: 3),
      ));
    } finally {
      isLoading.value = false;
    }
  }

  // Load more notifications
  Future<void> loadMore() async {
    if (!isSyncing.value && hasMoreNotifications.value) {
      await loadNotifications();
    }
  }

  // Filter by type
  Future<void> filterByType(String? type) async {
    selectedType.value = type;
    await loadNotifications(refresh: true);
  }

  // Mark single notification as read
  Future<void> markAsRead(String notificationId) async {
    try {
      await _repository.markAsRead(notificationId);

      final index = notifications.indexWhere((n) => n.id == notificationId);
      if (index != -1) {
        final notification = notifications[index];
        notifications[index] = PushNotification(
          id: notification.id,
          title: notification.title,
          body: notification.body,
          type: notification.type,
          orderId: notification.orderId,
          data: notification.data,
          isRead: true,
          createdAt: notification.createdAt,
          readAt: DateTime.now(),
        );
      }

      updateUnreadCount();
    } catch (e) {
      print('Error marking notification as read: $e');
    }
  }

  // Mark all notifications as read
  Future<void> markAllAsRead() async {
    try {
      isSyncing.value = true;
      await _repository.markAllAsRead();

      for (int i = 0; i < notifications.length; i++) {
        final notification = notifications[i];
        notifications[i] = PushNotification(
          id: notification.id,
          title: notification.title,
          body: notification.body,
          type: notification.type,
          orderId: notification.orderId,
          data: notification.data,
          isRead: true,
          createdAt: notification.createdAt,
          readAt: DateTime.now(),
        );
      }

      updateUnreadCount();
      Get.showSnackbar(const GetSnackBar(
        message: 'All notifications marked as read',
        backgroundColor: Colors.green,
        duration: Duration(seconds: 2),
      ));
    } catch (e) {
      errorMessage.value = e.toString();
      Get.showSnackbar(GetSnackBar(
        message: 'Failed to mark all as read',
        backgroundColor: Colors.red,
        duration: const Duration(seconds: 3),
      ));
    } finally {
      isSyncing.value = false;
    }
  }

  // Delete notification
  Future<void> deleteNotification(String notificationId) async {
    try {
      await _repository.deleteNotification(notificationId);
      notifications.removeWhere((n) => n.id == notificationId);
      updateUnreadCount();

      Get.showSnackbar(const GetSnackBar(
        message: 'Notification deleted',
        backgroundColor: Colors.green,
        duration: Duration(seconds: 2),
      ));
    } catch (e) {
      Get.showSnackbar(GetSnackBar(
        message: 'Failed to delete notification',
        backgroundColor: Colors.red,
        duration: const Duration(seconds: 3),
      ));
    }
  }

  // Clear all notifications
  Future<void> clearAllNotifications() async {
    try {
      isSyncing.value = true;
      await _repository.clearAll();
      notifications.clear();
      updateUnreadCount();

      Get.showSnackbar(const GetSnackBar(
        message: 'All notifications cleared',
        backgroundColor: Colors.green,
        duration: Duration(seconds: 2),
      ));
    } catch (e) {
      errorMessage.value = e.toString();
    } finally {
      isSyncing.value = false;
    }
  }

  // Load notification stats
  Future<void> loadNotificationStats() async {
    try {
      final stats = await _repository.getNotificationStats();
      notificationStats.value = stats;
    } catch (e) {
      print('Error loading notification stats: $e');
    }
  }

  // Load notification settings
  Future<void> loadNotificationSettings() async {
    try {
      final settings = await _repository.getNotificationSettings();
      notificationSettings.value = settings;
    } catch (e) {
      print('Error loading notification settings: $e');
      notificationSettings.value = NotificationSettings.defaultSettings();
    }
  }

  // Update notification settings
  Future<void> updateNotificationSettings(NotificationSettings settings) async {
    try {
      isSyncing.value = true;
      await _repository.updateNotificationSettings(settings);
      notificationSettings.value = settings;

      Get.showSnackbar(const GetSnackBar(
        message: 'Settings updated',
        backgroundColor: Colors.green,
        duration: Duration(seconds: 2),
      ));
    } catch (e) {
      errorMessage.value = e.toString();
      Get.showSnackbar(GetSnackBar(
        message: 'Failed to update settings',
        backgroundColor: Colors.red,
        duration: const Duration(seconds: 3),
      ));
    } finally {
      isSyncing.value = false;
    }
  }

  // Register FCM token
  Future<void> registerFCMToken(String token) async {
    try {
      await _repository.registerFCMToken(token);
      print('FCM token registered successfully');
    } catch (e) {
      print('Error registering FCM token: $e');
    }
  }

  // Update unread count
  void updateUnreadCount() {
    unreadNotifications.value = notifications.where((n) => !n.isRead).toList();
  }

  // Get unread count
  int getUnreadCount() => unreadNotifications.length;

  // Clear error
  void clearError() {
    errorMessage.value = null;
  }
}
