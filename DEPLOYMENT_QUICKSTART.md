# Deployment Quick Start

Fast reference guide for deploying Bioevera Driver app.

## 5-Minute Release Process

### Step 1: Prepare Code (1 min)
```bash
cd /path/to/driver_app
flutter clean && flutter pub get
flutter test
flutter analyze
```

### Step 2: Bump Version (1 min)
```bash
# Bumps version, commits, and creates git tag
./scripts/bump_version.sh patch  # or minor, or major
```

### Step 3: Build Releases (2 mins)
```bash
# Builds both iOS and Android for production
./scripts/build_release.sh 1.0.1 all
```

Output:
- `releases/1.0.1/bioevera-driver-1.0.1.ipa` (iOS)
- `releases/1.0.1/bioevera-driver-1.0.1.aab` (Android)

### Step 4: Submit to Stores (1 min setup)
- **iOS**: Upload IPA to App Store Connect
- **Android**: Upload AAB to Google Play Console

## Full Deployment Checklist

Complete checklist: See [DEPLOYMENT_CHECKLIST.md](./DEPLOYMENT_CHECKLIST.md)

Essential checks:
```
Before building:
☐ Tests passing (flutter test)
☐ Code clean (flutter analyze)
☐ API endpoints verified for prod
☐ Firebase prod configured
☐ Release notes prepared

Before submitting:
☐ IPA/AAB tested on physical device
☐ Screenshots verified
☐ Store listing complete
☐ Signing certificates valid
☐ Version number bumped
```

## Common Commands

```bash
# Version management
./scripts/bump_version.sh patch      # Bump patch version
./scripts/bump_version.sh minor      # Bump minor version
./scripts/bump_version.sh major      # Bump major version

# Building
./scripts/build_release.sh 1.0.0 ios     # Build iOS only
./scripts/build_release.sh 1.0.0 android # Build Android only
./scripts/build_release.sh 1.0.0 all     # Build both

# Manual builds
flutter build ipa --release --dart-define=ENV=prod
flutter build appbundle --release --dart-define=ENV=prod
flutter build apk --release                           # For testing

# Testing
flutter test
flutter analyze
flutter run --release
```

## Build Stages

### Development
```bash
flutter run --dart-define=ENV=dev
```

### Staging/Testing
```bash
flutter build apk --release --dart-define=ENV=staging
flutter build ipa --release --dart-define=ENV=staging
```

### Production
```bash
flutter build appbundle --release --dart-define=ENV=prod
flutter build ipa --release --dart-define=ENV=prod
```

## iOS App Store Submission Flow

1. **Prepare**
   ```bash
   ./scripts/bump_version.sh patch
   ./scripts/build_release.sh 1.0.0 ios
   ```

2. **Test**
   - Install on device
   - Verify all features work
   - Check location tracking, permissions, etc.

3. **Submit**
   - Go to [App Store Connect](https://appstoreconnect.apple.com)
   - Select your app → Version information
   - Upload IPA from `releases/1.0.0/bioevera-driver-1.0.0.ipa`
   - Add release notes
   - Submit for review

4. **Review** (24-48 hours typically)
   - Monitor status in App Store Connect
   - Be ready to respond to questions

5. **Approve & Release**
   - Once approved, select "Release this version"
   - Make live immediately or schedule

## Android Play Store Submission Flow

1. **Prepare**
   ```bash
   ./scripts/build_release.sh 1.0.0 android
   ```

2. **Test**
   - Install APK on multiple devices
   - Verify all features work
   - Check permissions, location, camera, etc.

3. **Submit**
   - Go to [Google Play Console](https://play.google.com/console)
   - Select your app → Release
   - Create new release
   - Upload AAB from `releases/1.0.0/bioevera-driver-1.0.0.aab`
   - Add release notes
   - Submit for review

4. **Review** (24-48 hours typically)
   - Monitor status in Play Console
   - Review may be faster/slower depending on category

5. **Release**
   - Once approved, select "Release to production"
   - Can stage rollout (e.g., 50% → 100%)

## Release Timeline

### Before Release (Day -2)
- Finalize features
- Complete testing
- Prepare store listings
- Create release notes

### Release Day (Day 0)
- Morning: Final tests
- Afternoon: Build releases
- Late afternoon: Submit to stores
- Evening: Monitor submissions

### After Release (Day +1 to +7)
- Monitor crashes/errors
- Respond to user reviews
- Fix any critical issues
- Check analytics

## Troubleshooting

### "Code Sign error"
```bash
# Fix iOS signing
cd ios
rm -rf Pods Podfile.lock
pod install
cd ..
```

### "Keystore file not found"
- Verify `android/key.properties` exists
- Verify path in `key.properties` is correct
- Check keystore file location

### "Build fails with version issues"
```bash
flutter clean
flutter pub get
flutter build appbundle --release
```

### "App crashes on launch"
```bash
# Check logs
flutter logs
# Or test more carefully
flutter run --release
```

## Important Files

- `pubspec.yaml` - Version, dependencies
- `android/app/build.gradle` - Android config
- `ios/Runner.xcodeproj` - iOS config
- `ios/Runner/Info.plist` - iOS permissions
- `android/app/src/main/AndroidManifest.xml` - Android permissions
- `DEPLOYMENT_SETUP.md` - Full deployment guide
- `DEPLOYMENT_CHECKLIST.md` - Complete checklist

## Key Secrets (Secure These!)

- iOS signing certificate & password
- iOS provisioning profile
- Android keystore file
- Android keystore password
- Firebase credentials
- API keys for production

**Never commit to git!**

## Monitoring After Release

### First 24 Hours
```
✓ App approved/live on both stores
✓ No critical crashes (< 0.1%)
✓ User ratings stable
✓ API endpoints responding normally
```

### First Week
```
✓ Crash rate < 0.1%
✓ No data loss
✓ Performance metrics normal
✓ User feedback positive
```

### Ongoing
- Weekly review of crashes
- Monthly analytics review
- Update release process based on learnings

## Resources

- [Full Deployment Guide](./DEPLOYMENT_SETUP.md)
- [Full Checklist](./DEPLOYMENT_CHECKLIST.md)
- [Flutter Deployment Docs](https://flutter.dev/docs/deployment)
- [App Store Connect Help](https://help.apple.com/app-store-connect/)
- [Google Play Console Help](https://support.google.com/googleplay/android-developer/)

## Support

For issues:
1. Check `DEPLOYMENT_SETUP.md` troubleshooting section
2. Review Flutter documentation
3. Contact app store support
4. Post in Flutter community

## Version History

| Version | Release Date | Status | Notes |
|---------|--------------|--------|-------|
| 1.0.0   | TBD          | Ready  | Initial release |

---

**Quick Deploy**: `./scripts/bump_version.sh patch && ./scripts/build_release.sh $(grep "version:" pubspec.yaml | awk '{print $2}' | cut -d+ -f1) all`

**Need help?** See [DEPLOYMENT_SETUP.md](./DEPLOYMENT_SETUP.md) for detailed instructions.
