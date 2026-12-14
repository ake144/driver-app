import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../models/rating_models.dart';
import '../repositories/rating_repository.dart';

class RatingController extends GetxController {
  final RatingRepository _repository = RatingRepository();

  // Observables
  var ratingStats = Rx<RatingStats?>(null);
  var ratings = <DriverRating>[].obs;
  var pendingRatings = <Map<String, dynamic>>[].obs;
  var isLoading = false.obs;
  var isSyncing = false.obs;
  var errorMessage = Rx<String?>(null);

  // Pagination
  var currentPage = 1.obs;
  var pageSize = 20.obs;
  var hasMoreRatings = true.obs;
  var minRatingFilter = Rx<double?>(null);

  // Driver ID
  late String driverId;

  @override
  void onInit() {
    super.onInit();
    // Get driver ID from arguments or auth controller
    final args = Get.arguments as Map<String, dynamic>?;
    driverId = args?['driverId'] ?? '';
  }

  // Load rating stats
  Future<void> loadRatingStats() async {
    try {
      isLoading.value = true;
      errorMessage.value = null;

      if (driverId.isEmpty) {
        throw Exception('Driver ID not provided');
      }

      final stats = await _repository.getDriverRatingStats(driverId);
      ratingStats.value = stats;
    } catch (e) {
      errorMessage.value = e.toString().replaceFirst('Exception: ', '');
      Get.showSnackbar(GetSnackBar(
        message: 'Failed to load rating stats',
        backgroundColor: Colors.red,
        duration: const Duration(seconds: 3),
      ));
    } finally {
      isLoading.value = false;
    }
  }

  // Load ratings with pagination
  Future<void> loadRatings({bool refresh = false}) async {
    try {
      if (refresh) {
        currentPage.value = 1;
        ratings.clear();
        hasMoreRatings.value = true;
      }

      isLoading.value = true;
      errorMessage.value = null;

      if (driverId.isEmpty) {
        throw Exception('Driver ID not provided');
      }

      final newRatings = await _repository.getDriverRatings(
        driverId: driverId,
        page: currentPage.value,
        limit: pageSize.value,
        minRating: minRatingFilter.value,
      );

      if (newRatings.isEmpty) {
        hasMoreRatings.value = false;
      } else {
        if (refresh) {
          ratings.assignAll(newRatings);
        } else {
          ratings.addAll(newRatings);
        }
        currentPage.value++;
      }
    } catch (e) {
      errorMessage.value = e.toString().replaceFirst('Exception: ', '');
      Get.showSnackbar(GetSnackBar(
        message: 'Failed to load ratings',
        backgroundColor: Colors.red,
        duration: const Duration(seconds: 3),
      ));
    } finally {
      isLoading.value = false;
    }
  }

  // Load more ratings
  Future<void> loadMore() async {
    if (!isSyncing.value && hasMoreRatings.value) {
      await loadRatings();
    }
  }

  // Filter by rating
  Future<void> filterByRating(double? minRating) async {
    minRatingFilter.value = minRating;
    await loadRatings(refresh: true);
  }

  // Load pending ratings
  Future<void> loadPendingRatings() async {
    try {
      isLoading.value = true;
      errorMessage.value = null;

      final pending = await _repository.getPendingRatings();
      pendingRatings.assignAll(pending);
    } catch (e) {
      errorMessage.value = e.toString().replaceFirst('Exception: ', '');
    } finally {
      isLoading.value = false;
    }
  }

  // Submit rating (for display - actual submission happens in customer app)
  Future<bool> viewRatingDetails(String ratingId) async {
    try {
      isLoading.value = true;
      errorMessage.value = null;

      await _repository.getRating(ratingId);
      return true;
    } catch (e) {
      errorMessage.value = e.toString().replaceFirst('Exception: ', '');
      Get.showSnackbar(GetSnackBar(
        message: 'Failed to load rating details',
        backgroundColor: Colors.red,
        duration: const Duration(seconds: 3),
      ));
      return false;
    } finally {
      isLoading.value = false;
    }
  }

  // Get rating color based on score
  Color getRatingColor(double rating) {
    if (rating >= 4.5) return Colors.green;
    if (rating >= 4.0) return Colors.lightGreen;
    if (rating >= 3.0) return Colors.orange;
    if (rating >= 2.0) return Colors.deepOrange;
    return Colors.red;
  }

  // Get rating label
  String getRatingLabel(double rating) {
    if (rating >= 4.5) return 'Excellent';
    if (rating >= 4.0) return 'Very Good';
    if (rating >= 3.0) return 'Good';
    if (rating >= 2.0) return 'Fair';
    return 'Poor';
  }

  // Calculate acceptance rate (4-5 stars / total)
  double getAcceptanceRate() {
    return ratingStats.value?.acceptancePercentage ?? 0;
  }

  // Clear error
  void clearError() {
    errorMessage.value = null;
  }
}
