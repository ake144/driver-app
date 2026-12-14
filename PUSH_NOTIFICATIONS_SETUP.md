# Push Notifications Setup Guide

This document explains how to set up Firebase Cloud Messaging (FCM) for push notifications in the Bioevera Driver app.

## Features Implemented

✅ **Notification Models** - PushNotification, NotificationSettings, NotificationStats
✅ **API Integration** - NotificationRepository for backend communication
✅ **State Management** - NotificationController (GetX) with pagination and filtering
✅ **UI Components** - Notifications screen with swipe-to-delete, settings dialog
✅ **Service Layer** - NotificationService for FCM initialization
✅ **Home Integration** - Notification bell icon with unread count badge
✅ **Notification Types** - ORDER_ASSIGNED, PAYMENT_RECEIVED, ORDER_UPDATED, SYSTEM, PROMOTION

## Firebase Setup Steps

### 1. Firebase Console Configuration

1. Go to [Firebase Console](https://console.firebase.google.com/)
2. Create a new project or select existing "Bioevera" project
3. Add both iOS and Android apps to the project

#### For Android:
- Package name: `com.bioevera.driver` (or your actual package name)
- Download `google-services.json`
- Place it in: `android/app/google-services.json`

#### For iOS:
- Bundle ID: `com.bioevera.driver` (or your actual bundle ID)
- Download `GoogleService-Info.plist`
- Add to Xcode project under Runner

### 2. Android Configuration

**File:** `android/app/build.gradle`

Add Google Services plugin:
```gradle
plugins {
    id 'com.google.gms.google-services'
}

dependencies {
    implementation 'com.google.firebase:firebase-messaging-ktx'
}
```

**File:** `android/build.gradle`

Add classpath:
```gradle
dependencies {
    classpath 'com.google.gms:google-services:4.3.15'
}
```

### 3. iOS Configuration

**File:** `ios/Podfile`

Uncomment/ensure platform is set:
```ruby
platform :ios, '11.0'

target 'Runner' do
  flutter_root = File.expand_path(File.join(packages_path, 'flutter'))
  load File.join(flutter_root, 'packages', 'flutter_tools', 'bin', 'podhelper')

  flutter_install_all_ios_pods File.dirname(File.realpath(__FILE__))
end
```

Install pods:
```bash
cd ios
pod install --repo-update
cd ..
```

### 4. Enable Notification Permissions

The app will automatically request notification permissions on Android 13+ and iOS 10+.

For older Android versions, ensure in `AndroidManifest.xml`:
```xml
<uses-permission android:name="android.permission.POST_NOTIFICATIONS" />
```

## Enabling Push Notifications

In the `NotificationService.initialize()` method (lib/services/notification_service.dart), uncomment the Firebase setup code:

```dart
Future<void> initialize() async {
  _controller = Get.find<NotificationController>();

  final FirebaseMessaging messaging = FirebaseMessaging.instance;

  // Request permission
  NotificationSettings settings = await messaging.requestPermission(
    alert: true,
    announcement: false,
    badge: true,
    carryForward: true,
    critical: false,
    provisional: false,
    sound: true,
  );

  if (settings.authorizationStatus == AuthorizationStatus.authorized) {
    print('User granted permission');

    // Get FCM token and register it
    final token = await messaging.getToken();
    if (token != null) {
      _controller.registerFCMToken(token);
    }

    // Listen for token refresh
    messaging.onTokenRefresh.listen((token) {
      _controller.registerFCMToken(token);
    });

    // Handle foreground messages
    FirebaseMessaging.onMessage.listen((RemoteMessage message) {
      _handleForegroundMessage(message);
    });

    // Handle background messages
    FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
      _handleMessageTap(message);
    });

    // Handle notification opened from terminated state
    final initialMessage = await messaging.getInitialMessage();
    if (initialMessage != null) {
      _handleMessageTap(initialMessage);
    }
  }
}
```

## Backend Integration

### Notification Model (Expected from Backend)

```json
{
  "id": "notification_id",
  "title": "New Order Assigned",
  "body": "Order #12345 has been assigned to you",
  "type": "ORDER_ASSIGNED",
  "orderId": "order_12345",
  "isRead": false,
  "createdAt": "2024-08-31T10:30:00Z",
  "data": {
    "custom_field": "value"
  }
}
```

### Required Backend Endpoints

```
GET  /notifications                  - Get notifications with pagination
GET  /notifications/stats             - Get notification stats (unread count)
GET  /notifications/settings          - Get user notification settings
PUT  /notifications/{id}/read         - Mark notification as read
PUT  /notifications/read-all          - Mark all notifications as read
PUT  /notifications/settings          - Update notification settings
POST /notifications/fcm-token         - Register FCM token
DELETE /notifications/{id}            - Delete notification
DELETE /notifications/clear-all       - Clear all notifications
```

### FCM Token Registration

The app will automatically register the FCM token when:
1. App initializes (first launch)
2. Token refreshes (Firebase rotates it periodically)

You need to implement the `POST /notifications/fcm-token` endpoint to store tokens.

## Testing Push Notifications

### Using Firebase Console:
1. Go to Messaging tab in Firebase Console
2. Create a new campaign
3. Select your app
4. Compose message
5. Click "Send test message"
6. Select a device or test by token

### Using curl:

```bash
curl -X POST https://fcm.googleapis.com/fcm/send \
  -H "Authorization: key=YOUR_SERVER_KEY" \
  -H "Content-Type: application/json" \
  -d '{
    "to": "DEVICE_FCM_TOKEN",
    "notification": {
      "title": "New Order",
      "body": "Order #123 assigned"
    },
    "data": {
      "type": "ORDER_ASSIGNED",
      "orderId": "123"
    }
  }'
```

## Notification Types & Colors

| Type | Icon | Color | Use Case |
|------|------|-------|----------|
| ORDER_ASSIGNED | shopping_bag | Blue | New order notification |
| PAYMENT_RECEIVED | attach_money | Green | Payment confirmation |
| ORDER_UPDATED | info | Orange | Status update |
| SYSTEM | warning | Red | System alerts |
| PROMOTION | local_offer | Purple | Promotional offers |

## Screens & Navigation

### Notifications Screen (`notifications_screen.dart`)

**Path:** `/notifications`

Features:
- List all notifications with pagination
- Swipe to delete individual notifications
- Pull to refresh
- Mark as read (single or all)
- Filter by notification type
- Notification settings dialog
- Clear all notifications

### Settings Dialog (`NotificationSettingsDialog`)

Allows users to toggle:
- Order notifications
- Payment notifications
- Promotional notifications
- Sound notifications
- Vibration notifications

Settings are synced with backend and stored in SharedPreferences.

## Notification Bell Badge

The home screen displays:
- Bell icon in AppBar
- Red badge with unread count
- Tap to navigate to notifications screen
- Updates in real-time via GetX observable

## Architecture

```
NotificationService (Singleton)
    ↓
NotificationController (GetX)
    ↓
NotificationRepository
    ↓
ApiClient (Dio)
```

**Data Flow:**
1. Firebase sends message
2. NotificationService handles it
3. Notification is added to controller
4. UI updates reactively via GetX

## Troubleshooting

### iOS Issues
- Ensure capabilities are enabled (Signing & Capabilities in Xcode)
- Check push notification entitlements
- Verify provisioning profile includes push notifications

### Android Issues
- Ensure google-services.json is in correct location
- Check Android manifest for INTERNET and POST_NOTIFICATIONS permissions
- Verify Firebase services in Play Console

### Token Not Registering
- Check network connectivity
- Verify backend endpoint is implemented
- Check NotificationController logs

### Notifications Not Received
- Verify FCM token is registered on backend
- Check Firebase Console for errors
- Ensure app has notification permissions
- Test with Firebase Console first before testing backend

## Dependencies Added

```yaml
firebase_core: ^2.24.0
firebase_messaging: ^14.6.0
```

## Next Steps

1. ✅ Complete Firebase setup (Android & iOS configs)
2. ✅ Implement backend endpoints
3. ✅ Test with Firebase Console
4. ✅ Test backend notification sending
5. ✅ Handle background notifications (optional advanced setup)

## Notes

- Notifications persist on device even if app is closed
- Unread count syncs across app sessions
- Settings are stored locally and synced with backend
- FCM token automatically refreshes (handled by Firebase SDK)
- Silent notifications don't trigger sound/vibration

## Support

For Firebase documentation: https://firebase.google.com/docs/cloud-messaging
For Flutter Firebase plugin: https://pub.dev/packages/firebase_messaging
