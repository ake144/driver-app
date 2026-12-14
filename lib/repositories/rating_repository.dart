import 'package:dio/dio.dart';
import '../core/network/api_client.dart';
import '../models/rating_models.dart';

class RatingRepository {
  final ApiClient _apiClient = ApiClient();

  // Get driver's rating stats
  Future<RatingStats> getDriverRatingStats(String driverId) async {
    try {
      final response = await _apiClient.get('drivers/$driverId/ratings/stats');

      if (response.statusCode == 200) {
        final data = response.data is Map
            ? response.data['data'] ?? response.data
            : response.data;
        return RatingStats.fromJson(data as Map<String, dynamic>);
      } else {
        throw Exception('Failed to fetch rating stats: ${response.statusMessage}');
      }
    } on DioException catch (e) {
      throw Exception('Failed to fetch rating stats: ${e.message}');
    } catch (e) {
      throw Exception('An error occurred: $e');
    }
  }

  // Get all ratings for a driver with pagination
  Future<List<DriverRating>> getDriverRatings({
    String? driverId,
    int page = 1,
    int limit = 20,
    double? minRating,
  }) async {
    try {
      final params = {
        'page': page,
        'limit': limit,
        if (minRating != null) 'minRating': minRating,
      };

      final endpoint = driverId != null
          ? 'drivers/$driverId/ratings'
          : 'ratings';

      final response = await _apiClient.get(
        endpoint,
        queryParameters: params,
      );

      if (response.statusCode == 200) {
        final data = response.data is Map
            ? (response.data['data'] ?? response.data['ratings'] ?? [])
            : response.data;

        return (data as List)
            .map((item) => DriverRating.fromJson(item as Map<String, dynamic>))
            .toList();
      } else {
        throw Exception('Failed to fetch ratings: ${response.statusMessage}');
      }
    } on DioException catch (e) {
      throw Exception('Failed to fetch ratings: ${e.message}');
    } catch (e) {
      throw Exception('An error occurred: $e');
    }
  }

  // Get pending ratings (orders that can be rated but haven't been yet)
  Future<List<Map<String, dynamic>>> getPendingRatings() async {
    try {
      final response = await _apiClient.get('ratings/pending');

      if (response.statusCode == 200) {
        final data = response.data is Map
            ? (response.data['data'] ?? response.data['pending'] ?? [])
            : response.data;

        return List<Map<String, dynamic>>.from(data as List);
      } else {
        throw Exception('Failed to fetch pending ratings: ${response.statusMessage}');
      }
    } on DioException catch (e) {
      throw Exception('Failed to fetch pending ratings: ${e.message}');
    } catch (e) {
      throw Exception('An error occurred: $e');
    }
  }

  // Submit a rating (called by customer after delivery)
  Future<DriverRating> submitRating(RatingSubmission submission) async {
    try {
      final response = await _apiClient.post(
        'ratings',
        data: submission.toJson(),
      );

      if (response.statusCode == 201 || response.statusCode == 200) {
        final data = response.data is Map
            ? response.data['data'] ?? response.data
            : response.data;
        return DriverRating.fromJson(data as Map<String, dynamic>);
      } else {
        throw Exception('Failed to submit rating: ${response.statusMessage}');
      }
    } on DioException catch (e) {
      throw Exception('Failed to submit rating: ${e.message}');
    } catch (e) {
      throw Exception('An error occurred: $e');
    }
  }

  // Update a rating (if customer changes their mind)
  Future<DriverRating> updateRating(String ratingId, RatingSubmission submission) async {
    try {
      final response = await _apiClient.put(
        'ratings/$ratingId',
        data: submission.toJson(),
      );

      if (response.statusCode == 200) {
        final data = response.data is Map
            ? response.data['data'] ?? response.data
            : response.data;
        return DriverRating.fromJson(data as Map<String, dynamic>);
      } else {
        throw Exception('Failed to update rating: ${response.statusMessage}');
      }
    } on DioException catch (e) {
      throw Exception('Failed to update rating: ${e.message}');
    } catch (e) {
      throw Exception('An error occurred: $e');
    }
  }

  // Get single rating
  Future<DriverRating> getRating(String ratingId) async {
    try {
      final response = await _apiClient.get('ratings/$ratingId');

      if (response.statusCode == 200) {
        final data = response.data is Map
            ? response.data['data'] ?? response.data
            : response.data;
        return DriverRating.fromJson(data as Map<String, dynamic>);
      } else {
        throw Exception('Failed to fetch rating: ${response.statusMessage}');
      }
    } on DioException catch (e) {
      throw Exception('Failed to fetch rating: ${e.message}');
    } catch (e) {
      throw Exception('An error occurred: $e');
    }
  }

  // Delete rating (if needed)
  Future<void> deleteRating(String ratingId) async {
    try {
      await _apiClient.delete('ratings/$ratingId');
    } on DioException catch (e) {
      throw Exception('Failed to delete rating: ${e.message}');
    } catch (e) {
      throw Exception('An error occurred: $e');
    }
  }

  // Get average rating for driver
  Future<double> getAverageRating(String driverId) async {
    try {
      final stats = await getDriverRatingStats(driverId);
      return stats.averageRating;
    } catch (e) {
      throw Exception('Failed to fetch average rating: $e');
    }
  }
}
