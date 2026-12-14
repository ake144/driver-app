# Bioevera Driver App

A Flutter mobile application for drivers to manage orders, track deliveries, and complete their profile verification on the Bioevera e-commerce platform.

## 📱 Features

- **Order Management**: View assigned orders, track status
- **Delivery Tracking**: Manage deliveries and update status
- **Profile Management**: Complete driver information and KYC verification
- **Payment Tracking**: Monitor earnings and withdrawal requests
- **Real-time Updates**: Automatic order status polling
- **Secure Authentication**: JWT token-based auth with secure storage
- **Offline Support**: Local caching for critical data

## 🏗️ Architecture

The app follows Clean Architecture principles with:

```
lib/
├── main.dart                 # App entry point
├── config/                   # Configuration & constants
├── core/
│   ├── network/              # API client & interceptors
│   ├── storage/              # Secure data storage
│   └── utils/                # Helpers & validators
├── models/                   # Data models
├── repositories/             # Data layer
├── controllers/              # Business logic (GetX)
├── screens/                  # UI screens
├── routes/                   # Navigation routes
├── theme/                    # App styling
└── widgets/                  # Reusable UI components
```

## 📋 Prerequisites

- Flutter 3.0+
- Dart 3.0+
- Android SDK 21+ or iOS 11+
- Git

## 🚀 Getting Started

### 1. Clone the repository
```bash
cd /path/to/driver_app
```

### 2. Install dependencies
```bash
flutter pub get
```

### 3. Configure API
Update `lib/config/app_config.dart` with your backend URL:
```dart
static const String baseUrl = 'https://api.bioevera.com/api/';
```

### 4. Run the app
```bash
flutter run
```

### 5. Build for release
```bash
# Android
flutter build apk --release

# iOS
flutter build ios --release
```

## 🔐 Authentication

The app uses JWT tokens for authentication:

1. **Login**: User enters credentials
2. **Token Storage**: JWT stored in secure storage
3. **Token Injection**: Automatically added to API headers
4. **Auto-Logout**: Token expiry triggers redirect to login

Tokens are stored using `flutter_secure_storage` for maximum security.

## 📡 API Integration

### Base URL
```
https://api.bioevera.com/api/
```

### Key Endpoints

| Endpoint | Method | Purpose |
|----------|--------|---------|
| `/auth/login` | POST | Driver login |
| `/orders` | GET | Get assigned orders |
| `/orders/:id` | GET/PUT | Get/update order |
| `/delivery` | POST/GET | Create/get delivery |
| `/delivery/:id/status` | PUT | Update delivery status |
| `/delivery/:id/kyc` | POST/GET | KYC registration |

### Authentication
All requests include:
```
Authorization: Bearer <jwt_token>
```

## 🎨 UI/UX Design

### Color Scheme
- **Primary**: `#4F46E5` (Indigo)
- **Secondary**: `#10B981` (Emerald)
- **Accent**: `#F59E0B` (Amber)
- **Danger**: `#EF4444` (Red)

### Responsive Design
- Optimized for all screen sizes
- Bottom navigation for easy access
- Floating action buttons for quick actions
- Fullscreen modals for important tasks

## 🔄 State Management

Using **GetX** for state management:

```dart
// Controller
class OrderController extends GetxController {
  var orders = <Order>[].obs;
  
  void fetchOrders() async {
    orders.value = await orderRepository.getOrders();
  }
}

// UI
class OrdersView extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return GetBuilder<OrderController>(
      builder: (controller) => ListView(
        children: controller.orders
            .map((order) => OrderCard(order: order))
            .toList(),
      ),
    );
  }
}
```

## 📦 Dependencies

```yaml
get: ^4.6.6                           # State management
dio: ^5.3.1                           # HTTP client
flutter_secure_storage: ^9.0.0        # Secure storage
intl: ^0.18.1                         # Localization
cached_network_image: ^3.2.3          # Image caching
image_picker: ^0.8.7+1                # Image selection
permission_handler: ^11.4.4           # Permissions
google_maps_flutter: ^2.2.5           # Maps
geolocator: ^9.0.2                    # GPS location
logger: ^2.0.1                        # Logging
```

## 📝 Development Guide

### Adding a New Screen

1. Create controller in `controllers/`
2. Create UI screen in `screens/`
3. Add route in `routes/app_routes.dart`
4. Implement GetX GetBuilder in UI

### Making API Calls

```dart
// Repository
class OrderRepository {
  final apiClient = ApiClient();
  
  Future<List<Order>> getOrders() async {
    final response = await apiClient.get('orders');
    return (response.data as List)
        .map((o) => Order.fromJson(o))
        .toList();
  }
}

// Controller
class OrderController extends GetxController {
  final repository = OrderRepository();
  
  Future<void> loadOrders() async {
    orders.value = await repository.getOrders();
  }
}
```

### Handling Errors

```dart
try {
  await repository.doSomething();
} on DioException catch (e) {
  Get.showSnackbar(GetSnackBar(
    message: 'Error: ${e.message}',
    backgroundColor: Colors.red,
  ));
}
```

## 🧪 Testing

```bash
# Run unit tests
flutter test

# Run integration tests
flutter test integration_test/

# Generate coverage
flutter test --coverage
```

## 🔒 Security Best Practices

1. **Token Security**: Store tokens in secure storage, never in SharedPreferences
2. **API Validation**: Validate all API responses
3. **Input Validation**: Validate user input before submission
4. **Error Handling**: Don't expose sensitive error details to users
5. **Logging**: Use Logger for debugging, not print()

## 📚 Code Style

- Follow [Dart style guide](https://dart.dev/guides/language/effective-dart/style)
- Use meaningful variable names
- Add documentation to public methods
- Keep functions small and focused

## 🐛 Debugging

```bash
# Run with verbose logging
flutter run -v

# Check device connectivity
flutter devices

# View logs
flutter logs

# Hot reload
Press r in console
```

## 📈 Performance Tips

1. Use `const` constructors where possible
2. Lazy-load heavy widgets
3. Cache network images
4. Use `GetBuilder` instead of `Obx` for expensive rebuilds
5. Implement pagination for lists

## 🤝 Contributing

1. Create a new branch: `git checkout -b feature/my-feature`
2. Make your changes
3. Test thoroughly
4. Create a pull request

## 📄 License

Proprietary - Bioevera Platform

## 📞 Support

For issues or questions, contact the development team.

## 🚦 Project Status

- **Phase 1**: ✅ Complete - Project setup, auth, API integration
- **Phase 2**: ⏳ In Progress - Orders management
- **Phase 3**: 📋 Planned - Profile & KYC
- **Phase 4**: 📋 Planned - Payments & Settings
- **Phase 5**: 📋 Planned - Maps & Notifications
