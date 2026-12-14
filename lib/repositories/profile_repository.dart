import 'package:dio/dio.dart';
import '../core/network/api_client.dart';
import '../models/profile_models.dart';

class ProfileRepository {
  final ApiClient _apiClient = ApiClient();

  // Get driver profile
  Future<DriverProfile> getProfile() async {
    try {
      final response = await _apiClient.get('users/me');

      if (response.statusCode == 200) {
        final data = response.data is Map
            ? response.data['data'] ?? response.data
            : response.data;
        return DriverProfile.fromJson(data as Map<String, dynamic>);
      } else {
        throw Exception('Failed to fetch profile: ${response.statusMessage}');
      }
    } on DioException catch (e) {
      if (e.response?.statusCode == 401) {
        throw Exception('Unauthorized. Please login again.');
      }
      final body = e.response?.data;
      final message = body is Map
          ? (body['error'] ?? body['message'] ?? 'Failed to fetch profile')
          : 'Failed to fetch profile: ${e.message}';
      throw Exception(message);
    } catch (e) {
      rethrow;
    }
  }

  // Update driver profile
  Future<DriverProfile> updateProfile(UpdateProfileRequest request) async {
    try {
      final response = await _apiClient.put(
        'users/me',
        data: request.toJson(),
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        final data = response.data is Map
            ? response.data['data'] ?? response.data
            : response.data;
        return DriverProfile.fromJson(data as Map<String, dynamic>);
      } else {
        throw Exception('Failed to update profile: ${response.statusMessage}');
      }
    } on DioException catch (e) {
      if (e.response?.statusCode == 400) {
        final body = e.response?.data;
        final message = body is Map
            ? (body['error'] ?? body['message'] ?? 'Invalid input')
            : 'Invalid input';
        throw Exception(message);
      }
      throw Exception('Failed to update profile: ${e.message}');
    } catch (e) {
      throw Exception('An error occurred: $e');
    }
  }

  // Upload profile image
  Future<String> uploadProfileImage(String imagePath) async {
    throw Exception('Profile photos are not available yet.');
  }

  // Get KYC status
  Future<KYCInfo> getKYCStatus() async {
    throw Exception('KYC status is not available yet.');
  }

  // Submit KYC documents
  Future<KYCInfo> submitKYCDocuments(List<String> documentPaths) async {
    throw Exception('KYC submission is not available yet.');
  }
}
