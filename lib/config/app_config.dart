import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class AppConfig {
  static const String baseUrl = 'https://api.bioevera.com/api/';
  static const String appName = 'Bioevera Driver';
  static const String appVersion = '1.0.0';

  // Secure storage for sensitive data
  static const FlutterSecureStorage secureStorage = FlutterSecureStorage();

  // API Keys
  static const String tokenKey = 'auth_token';
  static const String refreshTokenKey = 'refresh_token';
  static const String userDataKey = 'user_data';

  // Timeouts
  static const Duration apiTimeout = Duration(seconds: 60);
  static const Duration connectionTimeout = Duration(seconds: 30);

  static Future<void> initialize() async {
    // Initialize app configuration
    // This can be used for setting up any global configurations
  }

  // Get stored token
  static Future<String?> getToken() async {
    return await secureStorage.read(key: tokenKey);
  }

  // Save token
  static Future<void> saveToken(String token) async {
    await secureStorage.write(key: tokenKey, value: token);
  }

  // Clear all stored data
  static Future<void> clearAll() async {
    await secureStorage.deleteAll();
  }
}
