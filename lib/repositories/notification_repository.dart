import 'package:dio/dio.dart';
import '../core/network/api_client.dart';
import '../models/notification_models.dart';

class NotificationRepository {
  final ApiClient _apiClient = ApiClient();

  // Get notifications list
  Future<List<PushNotification>> getNotifications({
    int page = 1,
    int limit = 20,
    String? type,
  }) async {
    try {
      final params = {
        'page': page,
        'limit': limit,
        if (type != null) 'type': type,
      };

      final response = await _apiClient.get(
        'notifications',
        queryParameters: params,
      );

      if (response.statusCode == 200) {
        final data = response.data is Map
            ? (response.data['data'] ?? response.data['notifications'] ?? [])
            : response.data;

        return (data as List)
            .map((item) => PushNotification.fromJson(item as Map<String, dynamic>))
            .toList();
      } else {
        throw Exception('Failed to fetch notifications: ${response.statusMessage}');
      }
    } on DioException catch (e) {
      throw Exception('Failed to fetch notifications: ${e.message}');
    } catch (e) {
      throw Exception('An error occurred: $e');
    }
  }

  // Mark notification as read
  Future<void> markAsRead(String notificationId) async {
    try {
      await _apiClient.put(
        'notifications/$notificationId/read',
      );
    } on DioException catch (e) {
      throw Exception('Failed to mark as read: ${e.message}');
    } catch (e) {
      throw Exception('An error occurred: $e');
    }
  }

  // Mark all notifications as read
  Future<void> markAllAsRead() async {
    try {
      await _apiClient.put('notifications/read-all');
    } on DioException catch (e) {
      throw Exception('Failed to mark all as read: ${e.message}');
    } catch (e) {
      throw Exception('An error occurred: $e');
    }
  }

  // Delete notification
  Future<void> deleteNotification(String notificationId) async {
    try {
      await _apiClient.delete('notifications/$notificationId');
    } on DioException catch (e) {
      throw Exception('Failed to delete notification: ${e.message}');
    } catch (e) {
      throw Exception('An error occurred: $e');
    }
  }

  // Clear all notifications
  Future<void> clearAll() async {
    try {
      await _apiClient.delete('notifications/clear-all');
    } on DioException catch (e) {
      throw Exception('Failed to clear notifications: ${e.message}');
    } catch (e) {
      throw Exception('An error occurred: $e');
    }
  }

  // Get notification stats
  Future<NotificationStats> getNotificationStats() async {
    try {
      final response = await _apiClient.get('notifications/stats');

      if (response.statusCode == 200) {
        final data = response.data is Map
            ? response.data['data'] ?? response.data
            : response.data;
        return NotificationStats.fromJson(data as Map<String, dynamic>);
      } else {
        throw Exception('Failed to fetch stats: ${response.statusMessage}');
      }
    } on DioException catch (e) {
      throw Exception('Failed to fetch stats: ${e.message}');
    } catch (e) {
      throw Exception('An error occurred: $e');
    }
  }

  // Update notification settings
  Future<void> updateNotificationSettings(NotificationSettings settings) async {
    try {
      await _apiClient.put(
        'notifications/settings',
        data: settings.toJson(),
      );
    } on DioException catch (e) {
      throw Exception('Failed to update settings: ${e.message}');
    } catch (e) {
      throw Exception('An error occurred: $e');
    }
  }

  // Register FCM token
  Future<void> registerFCMToken(String token) async {
    try {
      await _apiClient.post(
        'notifications/fcm-token',
        data: {'fcmToken': token},
      );
    } on DioException catch (e) {
      throw Exception('Failed to register FCM token: ${e.message}');
    } catch (e) {
      throw Exception('An error occurred: $e');
    }
  }

  // Get notification settings
  Future<NotificationSettings> getNotificationSettings() async {
    try {
      final response = await _apiClient.get('notifications/settings');

      if (response.statusCode == 200) {
        final data = response.data is Map
            ? response.data['data'] ?? response.data
            : response.data;
        return NotificationSettings.fromJson(data as Map<String, dynamic>);
      } else {
        return NotificationSettings.defaultSettings();
      }
    } catch (e) {
      return NotificationSettings.defaultSettings();
    }
  }
}
