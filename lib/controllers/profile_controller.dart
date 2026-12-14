import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../models/profile_models.dart';
import '../repositories/profile_repository.dart';

class ProfileController extends GetxController {
  final ProfileRepository _profileRepository = ProfileRepository();

  // Observables
  var profile = Rx<DriverProfile?>(null);
  var isLoading = false.obs;
  var isSaving = false.obs;
  var errorMessage = Rx<String?>(null);
  var kycStatus = Rx<KYCInfo?>(null);

  @override
  void onInit() {
    super.onInit();
    loadProfile();
  }

  // Load driver profile
  Future<void> loadProfile() async {
    try {
      isLoading.value = true;
      errorMessage.value = null;

      profile.value = await _profileRepository.getProfile();
      kycStatus.value = null;
    } catch (e) {
      errorMessage.value = e.toString().replaceFirst('Exception: ', '');
    } finally {
      isLoading.value = false;
    }
  }

  // Update profile
  Future<bool> updateProfile({
    required String firstName,
    required String lastName,
    String? phone,
  }) async {
    try {
      isSaving.value = true;
      errorMessage.value = null;

      final request = UpdateProfileRequest(
        firstName: firstName,
        lastName: lastName,
        phone: phone,
      );

      profile.value = await _profileRepository.updateProfile(request);

      Get.showSnackbar(const GetSnackBar(
        message: 'Profile updated successfully!',
        backgroundColor: Colors.green,
        duration: Duration(seconds: 2),
      ));

      return true;
    } catch (e) {
      errorMessage.value = e.toString().replaceFirst('Exception: ', '');
      Get.showSnackbar(GetSnackBar(
        message: 'Failed to update profile',
        backgroundColor: Colors.red,
        duration: const Duration(seconds: 2),
      ));
      return false;
    } finally {
      isSaving.value = false;
    }
  }

  // Upload profile image
  Future<bool> uploadProfileImage(String imagePath) async {
    errorMessage.value = 'Profile photos are not available yet.';
    return false;
  }

  // Submit KYC documents
  Future<bool> submitKYCDocuments(List<String> documentPaths) async {
    errorMessage.value = 'KYC submission is not available yet.';
    return false;
  }

  // Clear error
  void clearError() {
    errorMessage.value = null;
  }

  // Get KYC status color
  Color getKYCStatusColor() {
    if (kycStatus.value == null) return Colors.grey;
    switch (kycStatus.value!.status) {
      case 'APPROVED':
        return Colors.green;
      case 'PENDING':
        return Colors.orange;
      case 'REJECTED':
        return Colors.red;
      case 'NOT_SUBMITTED':
        return Colors.blue;
      default:
        return Colors.grey;
    }
  }
}
