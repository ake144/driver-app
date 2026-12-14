import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../models/settings_models.dart';
import '../repositories/settings_repository.dart';

class SettingsController extends GetxController {
  final SettingsRepository _settingsRepository = SettingsRepository();

  // Observables
  var settings = Rx<AppSettings?>(null);
  var supportInfo = Rx<SupportInfo?>(null);
  var appInfo = Rx<AppInfo?>(null);
  var isLoading = false.obs;
  var isSaving = false.obs;
  var errorMessage = Rx<String?>(null);

  @override
  void onInit() {
    super.onInit();
    loadSettings();
  }

  // Load all settings
  Future<void> loadSettings() async {
    try {
      isLoading.value = true;
      errorMessage.value = null;

      // Initialize repo
      await _settingsRepository.init();

      // Load local settings
      settings.value = await _settingsRepository.getLocalSettings();

      // Load support info
      supportInfo.value = await _settingsRepository.getSupportInfo();

      // Load app info
      appInfo.value = await _settingsRepository.getAppInfo();
    } catch (e) {
      errorMessage.value = e.toString().replaceFirst('Exception: ', '');
    } finally {
      isLoading.value = false;
    }
  }

  // Update language
  Future<void> updateLanguage(String language) async {
    try {
      isSaving.value = true;

      if (settings.value != null) {
        final updated = AppSettings(
          language: language,
          notificationsEnabled: settings.value!.notificationsEnabled,
          pushNotificationsEnabled: settings.value!.pushNotificationsEnabled,
          emailNotificationsEnabled: settings.value!.emailNotificationsEnabled,
          orderNotifications: settings.value!.orderNotifications,
          paymentNotifications: settings.value!.paymentNotifications,
          promotionalNotifications: settings.value!.promotionalNotifications,
          theme: settings.value!.theme,
          autoLoginEnabled: settings.value!.autoLoginEnabled,
          appVersion: settings.value!.appVersion,
          lastUpdated: DateTime.now(),
        );

        await _settingsRepository.saveLocalSettings(updated);
        settings.value = updated;

        Get.showSnackbar(GetSnackBar(
          message: 'Language updated to ${language == 'en' ? 'English' : 'العربية'}',
          backgroundColor: Colors.green,
          duration: const Duration(seconds: 2),
        ));
      }
    } catch (e) {
      errorMessage.value = e.toString();
    } finally {
      isSaving.value = false;
    }
  }

  // Update theme
  Future<void> updateTheme(String theme) async {
    try {
      isSaving.value = true;

      if (settings.value != null) {
        final updated = AppSettings(
          language: settings.value!.language,
          notificationsEnabled: settings.value!.notificationsEnabled,
          pushNotificationsEnabled: settings.value!.pushNotificationsEnabled,
          emailNotificationsEnabled: settings.value!.emailNotificationsEnabled,
          orderNotifications: settings.value!.orderNotifications,
          paymentNotifications: settings.value!.paymentNotifications,
          promotionalNotifications: settings.value!.promotionalNotifications,
          theme: theme,
          autoLoginEnabled: settings.value!.autoLoginEnabled,
          appVersion: settings.value!.appVersion,
          lastUpdated: DateTime.now(),
        );

        await _settingsRepository.saveLocalSettings(updated);
        settings.value = updated;

        Get.showSnackbar(GetSnackBar(
          message: 'Theme updated',
          backgroundColor: Colors.green,
          duration: const Duration(seconds: 2),
        ));
      }
    } catch (e) {
      errorMessage.value = e.toString();
    } finally {
      isSaving.value = false;
    }
  }

  // Update notifications
  Future<void> updateNotifications({
    bool? pushEnabled,
    bool? emailEnabled,
    bool? orderNotifications,
    bool? paymentNotifications,
    bool? promotionalNotifications,
  }) async {
    try {
      isSaving.value = true;

      if (settings.value != null) {
        final updated = AppSettings(
          language: settings.value!.language,
          notificationsEnabled: settings.value!.notificationsEnabled,
          pushNotificationsEnabled: pushEnabled ?? settings.value!.pushNotificationsEnabled,
          emailNotificationsEnabled: emailEnabled ?? settings.value!.emailNotificationsEnabled,
          orderNotifications: orderNotifications ?? settings.value!.orderNotifications,
          paymentNotifications: paymentNotifications ?? settings.value!.paymentNotifications,
          promotionalNotifications: promotionalNotifications ?? settings.value!.promotionalNotifications,
          theme: settings.value!.theme,
          autoLoginEnabled: settings.value!.autoLoginEnabled,
          appVersion: settings.value!.appVersion,
          lastUpdated: DateTime.now(),
        );

        // Save locally
        await _settingsRepository.saveLocalSettings(updated);

        // Update on server
        try {
          await _settingsRepository.updateNotificationSettings(updated);
        } catch (e) {
          print('Error updating server settings: $e');
        }

        settings.value = updated;

        Get.showSnackbar(const GetSnackBar(
          message: 'Notification settings updated',
          backgroundColor: Colors.green,
          duration: Duration(seconds: 2),
        ));
      }
    } catch (e) {
      errorMessage.value = e.toString();
    } finally {
      isSaving.value = false;
    }
  }

  // Toggle auto-login
  Future<void> toggleAutoLogin(bool value) async {
    try {
      if (settings.value != null) {
        final updated = AppSettings(
          language: settings.value!.language,
          notificationsEnabled: settings.value!.notificationsEnabled,
          pushNotificationsEnabled: settings.value!.pushNotificationsEnabled,
          emailNotificationsEnabled: settings.value!.emailNotificationsEnabled,
          orderNotifications: settings.value!.orderNotifications,
          paymentNotifications: settings.value!.paymentNotifications,
          promotionalNotifications: settings.value!.promotionalNotifications,
          theme: settings.value!.theme,
          autoLoginEnabled: value,
          appVersion: settings.value!.appVersion,
          lastUpdated: DateTime.now(),
        );

        await _settingsRepository.saveLocalSettings(updated);
        settings.value = updated;
      }
    } catch (e) {
      errorMessage.value = e.toString();
    }
  }

  // Check for app update
  Future<bool> checkForUpdate() async {
    try {
      isLoading.value = true;
      appInfo.value = await _settingsRepository.getAppInfo();
      return appInfo.value?.updateAvailable ?? false;
    } catch (e) {
      errorMessage.value = e.toString();
      return false;
    } finally {
      isLoading.value = false;
    }
  }

  // Clear all data (logout)
  Future<void> clearAllData() async {
    try {
      isSaving.value = true;
      await _settingsRepository.clearAllData();
    } catch (e) {
      errorMessage.value = e.toString();
    } finally {
      isSaving.value = false;
    }
  }

  // Clear error
  void clearError() {
    errorMessage.value = null;
  }
}
