import 'package:get/get.dart';
import '../screens/splash/splash_screen.dart';
import '../screens/auth/login_screen.dart';
import '../screens/auth/register_screen.dart';
import '../screens/home/home_screen.dart';
import '../screens/orders/orders_list_screen.dart';
import '../screens/orders/order_details_screen.dart';
import '../screens/orders/order_status_update_screen.dart';
import '../screens/profile/profile_screen.dart';
import '../screens/profile/edit_profile_screen.dart';
import '../screens/kyc/kyc_screen.dart';
import '../screens/payments/payment_history_screen.dart';
import '../screens/settings/settings_screen.dart';
import '../screens/notifications/notifications_screen.dart';
import '../screens/ratings/driver_ratings_screen.dart';

class AppRoutes {
  static const String splash = '/splash';
  static const String login = '/login';
  static const String register = '/register';
  static const String home = '/home';
  static const String orders = '/orders';
  static const String orderDetails = '/order-details';
  static const String orderStatusUpdate = '/order-status-update';
  static const String profile = '/profile';
  static const String editProfile = '/edit-profile';
  static const String kyc = '/kyc';
  static const String paymentHistory = '/payment-history';
  static const String settings = '/settings';
  static const String notifications = '/notifications';
  static const String ratings = '/ratings';

  static final routes = [
    // Splash
    GetPage(
      name: splash,
      page: () => const SplashScreen(),
      transition: Transition.fade,
    ),
    // Auth
    GetPage(
      name: login,
      page: () => const LoginScreen(),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: register,
      page: () => const RegisterScreenWidget(),
      transition: Transition.rightToLeft,
    ),
    // Home & Orders
    GetPage(
      name: home,
      page: () => const HomeScreen(),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: orders,
      page: () => const OrdersListScreen(),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: orderDetails,
      page: () => const OrderDetailsScreen(),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: orderStatusUpdate,
      page: () => const OrderStatusUpdateScreen(),
      transition: Transition.rightToLeft,
    ),
    // Profile
    GetPage(
      name: profile,
      page: () => const ProfileScreen(),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: editProfile,
      page: () => const EditProfileScreen(),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: kyc,
      page: () => const KYCScreen(),
      transition: Transition.rightToLeft,
    ),
    // Payment & Settings
    GetPage(
      name: paymentHistory,
      page: () => const PaymentHistoryScreen(),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: settings,
      page: () => const SettingsScreen(),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: notifications,
      page: () => const NotificationsScreen(),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: ratings,
      page: () => const DriverRatingsScreen(),
      transition: Transition.rightToLeft,
    ),
  ];
}
