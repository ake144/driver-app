import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import '../core/network/api_client.dart';
import '../models/settings_models.dart';

class SettingsRepository {
  final ApiClient _apiClient = ApiClient();
  late SharedPreferences _prefs;

  Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
  }

  // Local Settings Management

  // Get local app settings
  Future<AppSettings> getLocalSettings() async {
    await init();
    final json = _prefs.getString('app_settings');
    if (json != null) {
      return AppSettings.fromJson(jsonDecode(json));
    }
    return AppSettings.defaultSettings();
  }

  // Save local app settings
  Future<void> saveLocalSettings(AppSettings settings) async {
    await init();
    await _prefs.setString('app_settings', jsonEncode(settings.toJson()));
  }

  // Update specific setting
  Future<void> updateSetting(String key, dynamic value) async {
    await init();
    final settings = await getLocalSettings();
    final json = jsonDecode(jsonEncode(settings.toJson()));

    json[key] = value;

    await _prefs.setString('app_settings', jsonEncode(json));
  }

  // Server Settings Management

  // Get support information
  Future<SupportInfo> getSupportInfo() async {
    try {
      final response = await _apiClient.get('settings/support');

      if (response.statusCode == 200) {
        final data = response.data is Map
            ? response.data['data'] ?? response.data
            : response.data;
        return SupportInfo.fromJson(data as Map<String, dynamic>);
      } else {
        throw Exception('Failed to fetch support info: ${response.statusMessage}');
      }
    } catch (e) {
      // Return default support info if fails
      return SupportInfo(
        phone: '+971 XX XXX XXXX',
        email: 'support@bioevera.com',
        whatsapp: '+971 XX XXX XXXX',
        website: 'https://bioevera.com',
        faqs: [],
      );
    }
  }

  // Get app info and check for updates
  Future<AppInfo> getAppInfo() async {
    try {
      final response = await _apiClient.get('settings/app-info');

      if (response.statusCode == 200) {
        final data = response.data is Map
            ? response.data['data'] ?? response.data
            : response.data;
        return AppInfo.fromJson(data as Map<String, dynamic>);
      } else {
        throw Exception('Failed to fetch app info: ${response.statusMessage}');
      }
    } catch (e) {
      return AppInfo(
        version: '1.0.0',
        buildNumber: '1',
        releaseNotes: '',
        releaseDate: DateTime.now(),
        updateAvailable: false,
      );
    }
  }

  // Update notification preferences on server
  Future<void> updateNotificationSettings(AppSettings settings) async {
    try {
      await _apiClient.put(
        'settings/notifications',
        data: {
          'pushNotificationsEnabled': settings.pushNotificationsEnabled,
          'emailNotificationsEnabled': settings.emailNotificationsEnabled,
          'orderNotifications': settings.orderNotifications,
          'paymentNotifications': settings.paymentNotifications,
          'promotionalNotifications': settings.promotionalNotifications,
        },
      );
    } catch (e) {
      throw Exception('Failed to update notification settings: ${e.toString()}');
    }
  }

  // Clear all local data
  Future<void> clearAllData() async {
    await init();
    await _prefs.clear();
  }

  // Get cached setting
  Future<dynamic> getCachedSetting(String key, dynamic defaultValue) async {
    await init();
    return _prefs.get(key) ?? defaultValue;
  }

  // Save cached setting
  Future<void> cacheSetting(String key, dynamic value) async {
    await init();
    if (value is String) {
      await _prefs.setString(key, value);
    } else if (value is int) {
      await _prefs.setInt(key, value);
    } else if (value is double) {
      await _prefs.setDouble(key, value);
    } else if (value is bool) {
      await _prefs.setBool(key, value);
    }
  }
}
