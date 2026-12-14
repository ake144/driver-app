import 'package:dio/dio.dart';
import '../config/app_config.dart';
import '../core/network/api_client.dart';
import '../models/auth_models.dart';

class AuthRepository {
  final ApiClient _apiClient = ApiClient();

  // Login with phone and password
  Future<LoginResponse> login(String phone, String password) async {
    try {
      final request = LoginRequest(phone: phone, password: password);
      final response = await _apiClient.post(
        'users/login',
        data: request.toJson(),
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        final loginResponse = LoginResponse.fromJson(response.data);
        _assertDriver(loginResponse.driver);

        // Save token to secure storage
        await AppConfig.saveToken(loginResponse.token);

        // Set auth header for future requests
        _apiClient.setAuthToken(loginResponse.token);

        return loginResponse;
      } else {
        throw Exception('Login failed: ${response.statusMessage}');
      }
    } on DioException catch (e) {
      if (e.response?.statusCode == 401) {
        throw Exception('Invalid phone number or password');
      } else if (e.response?.statusCode == 400) {
        final body = e.response?.data;
        final message = body is Map
            ? (body['error'] ?? body['message'] ?? 'Bad request')
            : 'Bad request';
        throw Exception(message);
      } else if (e.type == DioExceptionType.connectionTimeout) {
        throw Exception('Connection timeout. Please check your internet.');
      } else if (e.type == DioExceptionType.receiveTimeout) {
        throw Exception('Request timeout. Please try again.');
      } else {
        throw Exception('Login failed: ${e.message}');
      }
    } catch (e) {
      if (e is Exception) rethrow;
      throw Exception('An error occurred during login: $e');
    }
  }

  // Register new driver
  Future<LoginResponse> register({
    required String firstName,
    required String lastName,
    required String email,
    required String password,
    String? phone,
  }) async {
    try {
      final response = await _apiClient.post(
        'users',
        data: {
          'firstName': firstName,
          'lastName': lastName,
          'email': email,
          'password': password,
          'phone': phone,
          // The backend's User model keys this field `role` (see
          // admin/lib/services/users.ts CreateUserPayload) and expects an
          // upper-case value. Sending `userType` here was silently ignored,
          // so every driver signup landed with the backend's default role
          // (customer) instead of driver.
          'role': 'DRIVER', // Always driver
        },
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        final loginResponse = LoginResponse.fromJson(response.data);
        _assertDriver(loginResponse.driver);

        // Save token
        await AppConfig.saveToken(loginResponse.token);

        // Set auth header
        _apiClient.setAuthToken(loginResponse.token);

        return loginResponse;
      } else {
        throw Exception('Registration failed: ${response.statusMessage}');
      }
    } on DioException catch (e) {
      if (e.response?.statusCode == 400) {
        final message = e.response?.data['message'] ?? 'Invalid input';
        throw Exception(message);
      } else if (e.response?.statusCode == 409) {
        throw Exception('Email already exists');
      } else {
        throw Exception('Registration failed: ${e.message}');
      }
    } catch (e) {
      if (e is Exception) rethrow;
      throw Exception('An error occurred during registration: $e');
    }
  }

  // Verify existing token
  Future<Driver> verifyToken(String token) async {
    try {
      _apiClient.setAuthToken(token);

      final response = await _apiClient.get('users/me');

      if (response.statusCode == 200) {
        final userData = response.data is Map
            ? (response.data['data'] ?? response.data)
            : <String, dynamic>{};
        final driver =
            Driver.fromJson(Map<String, dynamic>.from(userData as Map));
        _assertDriver(driver);
        return driver;
      } else {
        throw Exception('Token verification failed');
      }
    } on DioException catch (e) {
      if (e.response?.statusCode == 401) {
        // Token is invalid or expired
        await AppConfig.clearAll();
        _apiClient.removeAuthToken();
        throw Exception('Session expired');
      }
      if (e.response?.statusCode == 403) {
        await AppConfig.clearAll();
        _apiClient.removeAuthToken();
      }
      final body = e.response?.data;
      final message = body is Map
          ? (body['error'] ?? body['message'] ?? 'Unable to verify session')
          : 'Unable to verify session: ${e.message}';
      throw Exception(message);
    } catch (e) {
      rethrow;
    }
  }

  // Logout
  Future<void> logout() async {
    try {
      await _apiClient.post('users/logout');
    } catch (e) {
      // Local session cleanup still runs if the remote logout is unavailable.
    } finally {
      // Always clear local data
      await AppConfig.clearAll();
      _apiClient.removeAuthToken();
    }
  }

  // Get stored token
  Future<String?> getStoredToken() async {
    return await AppConfig.getToken();
  }

  // Refresh token
  Future<String> refreshToken(String refreshToken) async {
    try {
      final response = await _apiClient.post(
        'users/refresh-token',
        data: {'refreshToken': refreshToken},
      );

      if (response.statusCode == 200) {
        final newToken = response.data['token'] ?? response.data['accessToken'];
        await AppConfig.saveToken(newToken);
        _apiClient.setAuthToken(newToken);
        return newToken;
      } else {
        throw Exception('Token refresh failed');
      }
    } catch (e) {
      await AppConfig.clearAll();
      _apiClient.removeAuthToken();
      throw Exception('Session expired. Please login again.');
    }
  }

  void _assertDriver(Driver driver) {
    if (driver.userType.toUpperCase() != 'DRIVER') {
      throw Exception('This account is not registered as a driver.');
    }
    if (!driver.isActive) {
      throw Exception('This driver account is inactive.');
    }
  }
}
