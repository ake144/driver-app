# Deployment Setup Guide

Complete guide for deploying the Bioevera Driver app to iOS App Store and Google Play Store.

## Pre-Deployment Checklist

- [ ] App version updated in pubspec.yaml
- [ ] All features tested on physical devices
- [ ] Screenshots captured for store listings
- [ ] App description and privacy policy prepared
- [ ] Firebase configured for production
- [ ] API endpoints verified for production
- [ ] All sensitive data removed from code
- [ ] Code obfuscation enabled for release builds
- [ ] Analytics and crash reporting configured

## Version Management

**File:** `pubspec.yaml`

```yaml
version: 1.0.0+1
```

Format: `major.minor.patch+buildNumber`

- **major**: Breaking changes (1.0.0 → 2.0.0)
- **minor**: New features (1.0.0 → 1.1.0)
- **patch**: Bug fixes (1.0.0 → 1.0.1)
- **buildNumber**: Incremented for every release (+1, +2, +3)

### Version Update Process
1. Update version in pubspec.yaml
2. Commit version change
3. Tag git commit: `git tag -a v1.0.0 -m "Release 1.0.0"`
4. Build and test
5. Release to stores

## iOS Deployment

### 1. Configure iOS Project

**File:** `ios/Podfile`

Ensure platform minimum version:
```ruby
platform :ios, '11.0'
```

**File:** `ios/Runner/Info.plist`

Add required keys:
```xml
<key>NSLocationWhenInUseUsageDescription</key>
<string>We need your location to track delivery progress</string>

<key>NSCameraUsageDescription</key>
<string>Camera access is needed for delivery proof photos</string>

<key>NSPhotoLibraryUsageDescription</key>
<string>Photo library access for profile pictures</string>

<key>NSMicrophoneUsageDescription</key>
<string>Microphone access for in-app communication</string>

<key>UIRequiredDeviceCapabilities</key>
<array>
  <string>gps</string>
  <string>location-services</string>
</array>

<key>LSRequiresIPhoneOS</key>
<true/>

<key>CFBundleDevelopmentRegion</key>
<string>en</string>

<key>CFBundleURLTypes</key>
<array>
  <dict>
    <key>CFBundleTypeRole</key>
    <string>Editor</string>
    <key>CFBundleURLName</key>
    <string>com.bioevera.driver</string>
    <key>CFBundleURLSchemes</key>
    <array>
      <string>com.bioevera.driver</string>
    </array>
  </dict>
</array>
```

### 2. Signing & Certificates

#### Create Signing Certificate
1. Go to [Apple Developer Account](https://developer.apple.com/account)
2. Certificates, Identifiers & Profiles → Certificates
3. Create new iOS App Development certificate
4. Download and add to Keychain

#### Create App ID
1. Identifiers → App IDs
2. Register new App ID:
   - **Bundle ID:** `com.bioevera.driver` (or your identifier)
   - **App Services:** Enable required capabilities
     - Push Notifications
     - HealthKit (if needed)
     - Location Services

#### Create Provisioning Profile
1. Profiles → Development
2. Create development provisioning profile with your App ID
3. Download and open in Xcode

**File:** `ios/Runner.xcodeproj/project.pbxproj`

Configure signing in Xcode:
```
Runner → Build Settings → Signing:
- Team ID: Your Apple Team ID
- Provisioning Profile: Select development profile
- Code Sign Style: Automatic
```

### 3. Build and Archive for App Store

#### Build Release App
```bash
flutter clean
flutter pub get
flutter build ios --release
```

#### Archive in Xcode
```bash
cd ios
xcodebuild -workspace Runner.xcworkspace \
  -scheme Runner \
  -configuration Release \
  -derivedDataPath build \
  -archivePath build/Runner.xcarchive \
  archive
```

Or use Xcode GUI:
1. Open `ios/Runner.xcworkspace`
2. Select "Generic iOS Device" or actual device
3. Product → Archive
4. Wait for build to complete

#### Export for App Store
1. Organizer → Select archive
2. Distribute App
3. Select "App Store Connect"
4. Follow prompts to sign and export
5. Review `.ipa` file

### 4. Submit to App Store Connect

1. Go to [App Store Connect](https://appstoreconnect.apple.com)
2. Create new app:
   - **Platform:** iOS
   - **Name:** Bioevera Driver
   - **Bundle ID:** com.bioevera.driver
   - **SKU:** unique-sku-id (e.g., bioevera-driver-1)

3. Fill in app information:
   - Pricing and Availability
   - App Information (description, keywords)
   - Screenshots (minimum 2, up to 5)
   - Preview video (optional)

4. Version Release Information:
   - Release Notes
   - Support URL
   - Privacy Policy URL

5. Build:
   - Select uploaded build
   - Complete version release information
   - Add any additional details

6. Submit for Review:
   - Check compliance
   - Add app review notes if needed
   - Submit

#### App Store Review Guidelines
- Ensure app complies with [Apple Review Guidelines](https://developer.apple.com/app-store/review/guidelines/)
- Common rejection reasons:
  - Missing privacy policy
  - Crashes on launch
  - Incomplete app (missing features)
  - Misleading screenshots/description
  - Excessive ads or permissions

### 5. TestFlight (Beta Testing)

Before App Store submission:

```bash
flutter build ipa --release
# or use Xcode archiving method
```

1. App Store Connect → TestFlight
2. Upload build
3. Add internal testers (your team)
4. Add external testers for wider testing
5. Monitor crash reports and feedback
6. Iterate until stable

**TestFlight Duration:**
- Internal testing: Immediate (1-2 hours)
- External testing: 24-48 hours for initial review

## Android Deployment

### 1. Configure Android Project

**File:** `android/app/build.gradle`

```gradle
android {
    compileSdkVersion 34
    
    defaultConfig {
        applicationId "com.bioevera.driver"
        minSdkVersion 21
        targetSdkVersion 34
        versionCode 1
        versionName "1.0.0"
    }
    
    buildTypes {
        release {
            signingConfig signingConfigs.release
            shrinkResources true
            minifyEnabled true
            proguardFiles getDefaultProguardFile('proguard-android-optimize.txt'), 'proguard-rules.pro'
        }
    }
}
```

### 2. Generate Upload Key

Create signing key for Play Store:
```bash
keytool -genkey -v -keystore ~/bioevera-driver-key.jks \
  -keyalg RSA -keysize 2048 -validity 10950 \
  -alias bioevera-driver-key
```

When prompted:
- Password: Strong password
- First/Last Name: Bioevera Driver
- Organization Unit: Engineering
- Organization: Bioevera
- City: Your City
- State: Your State
- Country: Your Country (2-letter code)

**IMPORTANT:** Save the key securely:
- Store `bioevera-driver-key.jks` in secure location
- Remember password
- Back up the key file
- Don't commit to git

### 3. Configure Signing

**File:** `android/key.properties` (create if doesn't exist)

```properties
storePassword=your_keystore_password
keyPassword=your_key_password
keyAlias=bioevera-driver-key
storeFile=path/to/bioevera-driver-key.jks
```

**Add to .gitignore:**
```
android/key.properties
*.jks
```

**File:** `android/app/build.gradle` (update)

```gradle
def keystoreProperties = new Properties()
def keystorePropertiesFile = rootProject.file('key.properties')
if (keystorePropertiesFile.exists()) {
    keystoreProperties.load(new FileInputStream(keystorePropertiesFile))
}

android {
    signingConfigs {
        release {
            keyAlias keystoreProperties['keyAlias']
            keyPassword keystoreProperties['keyPassword']
            storeFile keystoreProperties['storeFile'] ? file(keystoreProperties['storeFile']) : null
            storePassword keystoreProperties['storePassword']
        }
    }
    
    buildTypes {
        release {
            signingConfig signingConfigs.release
        }
    }
}
```

### 4. Build Release APK/AAB

#### Build App Bundle (Recommended)
```bash
flutter build appbundle --release
# Output: build/app/outputs/bundle/release/app-release.aab
```

#### Build APK
```bash
flutter build apk --release
# Output: build/app/outputs/apk/release/app-release.apk
```

### 5. Submit to Google Play Console

1. Go to [Google Play Console](https://play.google.com/console)
2. Create new app:
   - **Name:** Bioevera Driver
   - **Default language:** English
   - **Category:** Lifestyle or Business

3. Store listing:
   - **Short description:** (50 characters max)
   - **Full description:** (4000 characters max)
   - **Screenshots:** Upload 2-8 screenshots
   - **Feature graphic:** 1024x500px
   - **Icon:** 512x512px
   - **Video:** Optional YouTube link
   - **Privacy policy:** Required

4. App releases:
   - Content rating (questionnaire)
   - Target audience

5. Upload build:
   - Release → Create new release
   - Select AAB file
   - Add release notes

6. Review pricing and distribution:
   - Free or paid
   - Regional availability
   - Audience restrictions

7. Submit for review:
   - Check all requirements
   - Submit

#### Google Play Review Guidelines
- Review typically takes 24-48 hours
- Must comply with [Play Store Policies](https://play.google.com/about/developer-content-policy/)
- Common rejection reasons:
  - Insufficient permissions explanation
  - Crashes during testing
  - Misleading store listing
  - Battery/performance issues

### 6. Internal Testing Track

Before public release:

1. Internal testing → Create release
2. Upload app bundle
3. Add internal testers (your team)
4. Test for 1-2 weeks
5. Collect feedback
6. Monitor crash reports

**Testing Devices:**
- Minimum: 2 devices (one old, one new)
- Include various screen sizes
- Test on 4G, Wi-Fi, and offline

## Firebase Production Setup

### 1. Production Environment

**File:** `lib/config/app_config.dart`

```dart
class AppConfig {
  // Environment detection
  static const String environment = String.fromEnvironment('ENV', defaultValue: 'dev');
  
  // Base URLs
  static String get baseUrl {
    switch (environment) {
      case 'prod':
        return 'https://api.bioevera.com/v1';
      case 'staging':
        return 'https://staging-api.bioevera.com/v1';
      default:
        return 'http://localhost:3000/v1';
    }
  }
  
  // Firebase config
  static const String firebaseProjectId = 'bioevera-driver-prod';
}
```

### 2. Update Firebase Console

1. Go to [Firebase Console](https://console.firebase.google.com/)
2. Select your Bioevera project
3. Settings → Project settings
4. Add Android and iOS apps with production bundle IDs
5. Download updated `google-services.json` and `GoogleService-Info.plist`
6. Replace in project

### 3. Enable Firebase Monitoring

- Analytics
- Crashlytics
- Performance Monitoring
- Remote Config (for feature flags)

## Environment Configuration

### Build Command with Environment

**Development:**
```bash
flutter run --dart-define=ENV=dev
```

**Staging:**
```bash
flutter build apk --release --dart-define=ENV=staging
flutter build ipa --release --dart-define=ENV=staging
```

**Production:**
```bash
flutter build appbundle --release --dart-define=ENV=prod
flutter build ipa --release --dart-define=ENV=prod
```

## Release Checklist

### Code
- [ ] All features tested end-to-end
- [ ] No debug prints or console logs
- [ ] No sensitive data in code
- [ ] Error handling complete
- [ ] Performance optimized
- [ ] Responsive on all screen sizes

### Configuration
- [ ] API endpoints verified for production
- [ ] Firebase configured for production
- [ ] App version updated
- [ ] Build number incremented
- [ ] Environment set to production

### iOS
- [ ] Bundle ID correct
- [ ] Signing certificate valid
- [ ] Provisioning profile valid
- [ ] Screenshots prepared (at least 2)
- [ ] Privacy policy URL added
- [ ] Support URL added
- [ ] AppStore description complete

### Android
- [ ] Application ID correct
- [ ] Signing key secure and backed up
- [ ] App bundle built and tested
- [ ] Screenshots prepared (at least 2)
- [ ] Privacy policy URL added
- [ ] Content rating questionnaire complete
- [ ] Play Console description complete

### Testing
- [ ] Tested on iOS 12+ devices
- [ ] Tested on Android 5.0+ devices
- [ ] Tested on slow network (3G)
- [ ] Tested offline behavior
- [ ] Tested location permissions
- [ ] Tested camera permissions
- [ ] Battery consumption checked
- [ ] Data usage checked

### Documentation
- [ ] Release notes prepared
- [ ] Known issues documented
- [ ] User guide created (if needed)
- [ ] Support contact info provided

## Post-Release Monitoring

### First 24 Hours
- Monitor crash reports in Firebase Crashlytics
- Check app reviews and ratings
- Monitor server API error rates
- Monitor user engagement metrics
- Have team on-call for critical issues

### First Week
- Fix any critical bugs
- Respond to user reviews
- Monitor performance metrics
- Check user feedback

### Ongoing
- Monthly updates with improvements
- Security patches as needed
- Feature releases every 2-4 weeks
- Monitor analytics and user behavior

## Troubleshooting

### iOS Issues

**Build fails: "No provisioning profiles found"**
- Check bundle ID matches App ID
- Verify provisioning profile is valid
- Re-download provisioning profile

**App Store rejection: "Incomplete app"**
- Ensure all permissions have usage descriptions
- Test app on TestFlight
- Verify all features are working

**Build fails: "Certificate has expired"**
- Renew certificate in Apple Developer Portal
- Update provisioning profile
- Re-sign app

### Android Issues

**Build fails: "Could not find matching keystore"**
- Verify key.properties path is correct
- Check keystore file exists
- Verify password is correct

**Play Store rejection: "App crashes on startup"**
- Test on actual Android devices
- Check Firebase Crashlytics for error
- Review build configuration

**Build fails: "Unable to parse command line"**
- Clean build: `flutter clean`
- Update Flutter: `flutter upgrade`
- Rebuild: `flutter build appbundle --release`

## Performance Optimization

### Release Build
```bash
# Enable code obfuscation
flutter build apk --release --obfuscate --split-debug-info=debug/
flutter build ipa --release --obfuscate --split-debug-info=debug/
```

### Code Size
- Remove unused packages
- Enable shrinkResources (Android)
- Use tree-shaking for Dart code
- Lazy load images

### APK/AAB Size
- Target typical app size: 50-100 MB
- Use split APKs by architecture (Android)
- Compress images
- Remove unused assets

## Monitoring & Analytics

### Firebase Analytics
- Track app opens
- Track user journeys
- Track feature usage
- Identify drop-off points

### Crashlytics
- Monitor crashes
- Track ANRs (Application Not Responding)
- Get stack traces
- Prioritize fixes

### Performance Monitoring
- App startup time
- Screen load times
- API response times
- Battery consumption

## Versioning Strategy

**Semantic Versioning:** MAJOR.MINOR.PATCH

- **MAJOR (1.0.0):** Breaking changes
  - Major new features
  - UI overhaul
  - Architecture changes

- **MINOR (1.1.0):** New features (backward compatible)
  - New order types
  - New payment methods
  - New notification categories

- **PATCH (1.0.1):** Bug fixes
  - Location tracking fixes
  - API error handling
  - UI polish

## Release Schedule

**Recommended:**
- Major releases: Every 3-6 months
- Minor releases: Every 2-4 weeks
- Patch releases: As needed for critical bugs
- Hot fixes: Within 24 hours for P0 issues

## Support & Documentation

### User Support
- In-app help documentation
- FAQ section
- Support email: support@bioevera.com
- Support phone number

### Developer Documentation
- Deployment runbook
- Emergency rollback procedures
- Post-mortem process for issues
- On-call rotation

## Useful Links

- [Flutter Deployment](https://flutter.dev/docs/deployment)
- [App Store Connect Help](https://help.apple.com/app-store-connect/)
- [Google Play Console Help](https://support.google.com/googleplay/android-developer/)
- [Firebase Documentation](https://firebase.google.com/docs)
- [Apple Review Guidelines](https://developer.apple.com/app-store/review/guidelines/)
- [Google Play Policies](https://play.google.com/about/developer-content-policy/)

## Next Steps

After deployment:
1. ✅ Monitor crashes and errors
2. ✅ Respond to user reviews
3. ✅ Plan next release features
4. ✅ Gather user feedback
5. ✅ Start next development cycle
