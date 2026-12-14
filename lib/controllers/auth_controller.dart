import 'package:get/get.dart';
import '../models/auth_models.dart';
import '../repositories/auth_repository.dart';
import '../routes/app_routes.dart';

class AuthController extends GetxController {
  final AuthRepository _authRepository = AuthRepository();

  // Observables
  var isLoading = false.obs;
  var isLoggedIn = false.obs;
  var driver = Rx<Driver?>(null);
  var errorMessage = Rx<String?>(null);

  @override
  void onInit() {
    super.onInit();
    // Check if user is already logged in
    _checkExistingSession();
  }

  // Check if there's an existing valid session
  Future<void> _checkExistingSession() async {
    try {
      isLoading.value = true;
      final token = await _authRepository.getStoredToken();

      if (token != null && token.isNotEmpty) {
        // Verify token is still valid
        final verifiedDriver = await _authRepository.verifyToken(token);
        driver.value = verifiedDriver;
        isLoggedIn.value = true;

        // Navigate to home
        Get.offAllNamed(AppRoutes.home);
      } else {
        // No stored session, leave the splash screen for login
        Get.offAllNamed(AppRoutes.login);
      }
    } catch (e) {
      // Session invalid or expired, fall back to login
      isLoggedIn.value = false;
      driver.value = null;
      Get.offAllNamed(AppRoutes.login);
    } finally {
      isLoading.value = false;
    }
  }

  // Login with phone and password
  Future<bool> login(String phone, String password) async {
    try {
      isLoading.value = true;
      errorMessage.value = null;

      final response = await _authRepository.login(phone, password);

      driver.value = response.driver;
      isLoggedIn.value = true;

      // Navigate to home
      Get.offAllNamed(AppRoutes.home);

      return true;
    } catch (e) {
      errorMessage.value = e.toString().replaceFirst('Exception: ', '');
      isLoggedIn.value = false;
      return false;
    } finally {
      isLoading.value = false;
    }
  }

  // Register new driver
  Future<bool> register({
    required String firstName,
    required String lastName,
    required String email,
    required String password,
    String? phone,
  }) async {
    try {
      isLoading.value = true;
      errorMessage.value = null;

      final response = await _authRepository.register(
        firstName: firstName,
        lastName: lastName,
        email: email,
        password: password,
        phone: phone,
      );

      driver.value = response.driver;
      isLoggedIn.value = true;

      // Navigate to home
      Get.offAllNamed(AppRoutes.home);

      return true;
    } catch (e) {
      errorMessage.value = e.toString().replaceFirst('Exception: ', '');
      isLoggedIn.value = false;
      return false;
    } finally {
      isLoading.value = false;
    }
  }

  // Logout
  Future<void> logout() async {
    try {
      isLoading.value = true;
      await _authRepository.logout();

      driver.value = null;
      isLoggedIn.value = false;
      errorMessage.value = null;

      // Navigate to login
      Get.offAllNamed(AppRoutes.login);
    } catch (e) {
      errorMessage.value = e.toString();
    } finally {
      isLoading.value = false;
    }
  }

  // Clear error message
  void clearError() {
    errorMessage.value = null;
  }

  // Update driver profile (after profile updates)
  void updateDriver(Driver updatedDriver) {
    driver.value = updatedDriver;
  }
}
