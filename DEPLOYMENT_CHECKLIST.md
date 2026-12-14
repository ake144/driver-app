# Deployment Checklist

Complete checklist for deploying Bioevera Driver app to production.

## 1. Pre-Release Preparation (2-3 days before release)

### Code Quality
- [ ] All tests passing (`flutter test`)
- [ ] Analysis clean (`flutter analyze`)
- [ ] No debug prints or console logs
- [ ] No TODOs in critical code
- [ ] Code review completed
- [ ] Performance profiling done
- [ ] Memory leak check passed

### Features & Functionality
- [ ] All planned features working
- [ ] Edge cases handled
- [ ] Error messages user-friendly
- [ ] Offline functionality tested
- [ ] Slow network tested (3G)
- [ ] Dark mode tested
- [ ] All screen sizes tested
- [ ] All permissions working correctly

### Configuration
- [ ] API endpoints verified for production
- [ ] Environment variables set correctly
- [ ] Firebase configured for production
- [ ] Sensitive data removed from code
- [ ] No hardcoded tokens/API keys
- [ ] Analytics enabled
- [ ] Crash reporting enabled

### Testing on Devices
- [ ] iOS 12+ devices tested
- [ ] Android 5.0+ devices tested
- [ ] Tested on actual devices (not simulators only)
- [ ] Location tracking works
- [ ] Camera permissions work
- [ ] Photo library access works
- [ ] Background services work
- [ ] Battery usage acceptable
- [ ] Data usage acceptable

## 2. Version Management (1 day before release)

### Update Version
```bash
# Bump version (patch, minor, or major)
./scripts/bump_version.sh patch

# Verify version updated
grep "^version:" pubspec.yaml
```

- [ ] Version bumped in pubspec.yaml
- [ ] Build number incremented
- [ ] Semantic versioning followed
- [ ] Version tag created in git
- [ ] Release notes prepared

### Prepare Release Notes
- [ ] List all features added
- [ ] List all bugs fixed
- [ ] List known issues (if any)
- [ ] Add installation instructions
- [ ] Add compatibility notes

## 3. iOS Preparation (1 day before release)

### Certificates & Signing
- [ ] Distribution certificate valid
- [ ] App ID created in Apple Developer Portal
- [ ] Provisioning profile updated
- [ ] Provisioning profile downloaded
- [ ] Code signing settings correct in Xcode
- [ ] Team ID set correctly

### App Configuration
- [ ] Bundle ID correct: `com.bioevera.driver`
- [ ] Minimum iOS version set: 11.0+
- [ ] Info.plist permissions complete
- [ ] Required capabilities enabled
- [ ] Push notifications enabled
- [ ] Location services enabled

### Build & Archive
- [ ] Clean build: `flutter clean && flutter pub get`
- [ ] IPA built without errors: `flutter build ipa --release`
- [ ] Archive size acceptable (should be <100MB)
- [ ] Build runs without crashes

### App Store Connect Setup
- [ ] App created in App Store Connect
- [ ] SKU assigned
- [ ] Bundle ID matches
- [ ] Ratings configured
- [ ] Content rating questionnaire completed

### Store Listing
- [ ] App name: "Bioevera Driver"
- [ ] Subtitle added
- [ ] Description complete (4000 chars max)
- [ ] Keywords optimized (5-30 characters)
- [ ] Screenshots uploaded (minimum 2):
  - Delivery Tracking
  - Order Management
  - Earnings Dashboard
  - Profile/Settings
  - Ratings View
- [ ] Feature graphic uploaded (1024x500px)
- [ ] App icon (1024x1024px) added
- [ ] Support URL added
- [ ] Privacy policy URL added
- [ ] Category selected: Lifestyle or Business

### Compliance & Legal
- [ ] Privacy policy reviewed
- [ ] Terms of service reviewed
- [ ] GDPR compliance checked
- [ ] Data collection practices disclosed
- [ ] Third-party libraries acknowledged
- [ ] Export compliance (if needed)

## 4. Android Preparation (1 day before release)

### Signing Configuration
- [ ] Keystore file created and secured
- [ ] key.properties configured
- [ ] key.properties added to .gitignore
- [ ] Keystore password secured
- [ ] Alias password secured
- [ ] Keystore backed up securely

### App Configuration
- [ ] Application ID correct: `com.bioevera.driver`
- [ ] Minimum SDK: 21
- [ ] Target SDK: 34
- [ ] Version code incremented
- [ ] Version name matches pubspec.yaml

### Build
- [ ] Permissions reviewed in AndroidManifest.xml
- [ ] App bundle built: `flutter build appbundle --release`
- [ ] APK built for testing: `flutter build apk --release`
- [ ] AAB size acceptable (<150MB)
- [ ] APK size acceptable (<50MB)
- [ ] Build signed correctly

### APK/AAB Testing
- [ ] APK installed on physical device
- [ ] All features work on device
- [ ] No crashes during testing
- [ ] Permissions work correctly
- [ ] Location tracking works
- [ ] Database operations work
- [ ] Network requests work

### Google Play Console Setup
- [ ] App created in Play Console
- [ ] Package name set: `com.bioevera.driver`
- [ ] App category selected
- [ ] Content rating questionnaire completed
- [ ] Target audience set

### Store Listing
- [ ] App name: "Bioevera Driver"
- [ ] Short description (<80 chars)
- [ ] Full description complete (4000 chars)
- [ ] Screenshots uploaded (minimum 2, up to 8):
  - Delivery tracking
  - Order management
  - Payment tracking
  - Driver profile
  - Settings/Notifications
- [ ] Feature graphic (1024x500px)
- [ ] Icon (512x512px)
- [ ] Support URL added
- [ ] Privacy policy URL added
- [ ] Contact email set

### Content Rating
- [ ] Questionnaire completed accurately
- [ ] All questions answered
- [ ] Content rating assigned
- [ ] Age rating appropriate

## 5. Build & Testing (Day of release)

### Final Builds
- [ ] iOS IPA built and tested
- [ ] Android AAB built and tested
- [ ] Android APK built for manual verification
- [ ] All builds signed correctly

### Final Testing
- [ ] Smoke test on iOS device
- [ ] Smoke test on Android device
- [ ] App launches without crashes
- [ ] Main features functional
- [ ] Network requests work
- [ ] Location tracking works
- [ ] Permissions work
- [ ] Logging out and back in works

### Release Builds Ready
- [ ] iOS IPA ready for submission
- [ ] Android AAB ready for submission
- [ ] Release notes finalized
- [ ] Screenshots verified
- [ ] Metadata verified

## 6. Store Submission (Day of release)

### iOS App Store
- [ ] Log in to App Store Connect
- [ ] Select app and version
- [ ] Upload IPA or select from builds
- [ ] Verify build details
- [ ] Review version release information
- [ ] Add release notes
- [ ] Verify app compliance
- [ ] Add app review notes (if needed)
- [ ] Accept developer agreement
- [ ] Submit for review
- [ ] Verify submission received

### Android Google Play
- [ ] Log in to Google Play Console
- [ ] Select app
- [ ] Create new release
- [ ] Select internal testing or production
- [ ] Upload AAB
- [ ] Verify app details
- [ ] Add release notes
- [ ] Verify compliance
- [ ] Submit release
- [ ] Verify submission received

### Documentation
- [ ] Save submission email/confirmation
- [ ] Document submission time
- [ ] Document submission version
- [ ] Create internal deployment note

## 7. Post-Submission Monitoring (First 24 hours)

### Monitor Apps
- [ ] iOS app approved/rejected status
- [ ] Android app approved/rejected status
- [ ] Check App Store app page
- [ ] Check Play Store app page
- [ ] Verify version is live (if approved)

### Monitor Backend
- [ ] Monitor API error rates
- [ ] Check database performance
- [ ] Monitor server resources
- [ ] Check for unusual activity

### Monitor Firebase
- [ ] Check Crashlytics for crashes
- [ ] Check Analytics events firing
- [ ] Monitor performance metrics
- [ ] Check for exceptions

### User Support
- [ ] Monitor reviews and ratings
- [ ] Respond to user issues
- [ ] Check support email
- [ ] Have team on-call

### Rollback Ready
- [ ] Previous version still available
- [ ] Rollback procedure documented
- [ ] Team knows how to rollback
- [ ] Communication plan ready

## 8. First Week Monitoring

### Quality
- [ ] Crash rate < 0.1%
- [ ] ANR rate < 0.01%
- [ ] Error-free API calls
- [ ] No data corruption
- [ ] No security issues

### Performance
- [ ] App launch < 3 seconds
- [ ] Screen load < 1 second
- [ ] API response < 2 seconds
- [ ] No memory leaks
- [ ] Battery impact minimal

### User Feedback
- [ ] Rating trend stable or positive
- [ ] No trending negative reviews
- [ ] Support tickets manageable
- [ ] No critical reported bugs
- [ ] Users positive about release

### Metrics
- [ ] Daily active users as expected
- [ ] Retention rate normal
- [ ] Feature usage as expected
- [ ] No unusual user behavior

## 9. Issues Found (If any)

### Critical Issues (Fix immediately)
- [ ] Reproduce issue on device
- [ ] Identify root cause
- [ ] Implement fix
- [ ] Test thoroughly
- [ ] Create new build
- [ ] Submit hotfix release

### Non-Critical Issues (Next release)
- [ ] Log in issue tracker
- [ ] Add to next sprint
- [ ] Prioritize appropriately
- [ ] Plan for next release

## 10. Closure Checklist

### Documentation
- [ ] Deployment notes completed
- [ ] Issues documented
- [ ] Lessons learned captured
- [ ] Post-mortem scheduled (if issues)

### Cleanup
- [ ] Local build artifacts removed
- [ ] Temporary files cleaned up
- [ ] Build caches verified
- [ ] Keystore secure

### Celebration & Communication
- [ ] Announce release to team
- [ ] Thank testers and contributors
- [ ] Communicate with users
- [ ] Share metrics with stakeholders

## 11. Long-term Monitoring (Ongoing)

### Weekly
- [ ] Review crash reports
- [ ] Check user feedback
- [ ] Monitor key metrics
- [ ] Plan next features

### Monthly
- [ ] Analyze user analytics
- [ ] Review app performance
- [ ] Identify improvement areas
- [ ] Plan next release
- [ ] Update documentation

### Per-Release
- [ ] Debrief with team
- [ ] Update deployment docs
- [ ] Share what went well/poorly
- [ ] Improve process

## Tools & Scripts

### Available Scripts
- `./scripts/bump_version.sh [major|minor|patch]` - Bump version
- `./scripts/build_release.sh <version> <platform>` - Build release
- CI/CD via GitHub Actions (`.github/workflows/release.yml`)

### Commands Reference

```bash
# Clean and prepare
flutter clean && flutter pub get

# Run tests
flutter test

# Run analysis
flutter analyze

# Build iOS
flutter build ipa --release --dart-define=ENV=prod

# Build Android
flutter build appbundle --release --dart-define=ENV=prod

# Build APK (testing)
flutter build apk --release

# Build with obfuscation
flutter build ipa --release --obfuscate --split-debug-info=debug/

# Version management
./scripts/bump_version.sh patch
./scripts/build_release.sh 1.0.0 all
```

## Emergency Procedures

### Critical Bug Found in Production
1. Create branch: `hotfix/issue-name`
2. Fix bug locally
3. Test thoroughly
4. Bump patch version
5. Build new release
6. Submit to both stores
7. Monitor for any issues
8. Merge hotfix to main

### App Rejected by Store
1. Read rejection reason carefully
2. Address specific requirements
3. Make necessary changes
4. Re-test locally
5. Resubmit with explanation

### Urgent Rollback Needed
1. Get approval from team lead
2. Restore previous version from git tag
3. Re-submit to stores
4. Communicate with users
5. Post-mortem meeting

## Key Contacts

- **iOS Signing**: Developer account owner
- **Android Signing**: Keystore file holder
- **Firebase Access**: Firebase project owner
- **App Store Access**: App Store Connect admin
- **Play Store Access**: Google Play Console admin
- **On-Call Lead**: [Name and contact]
- **Support Contact**: support@bioevera.com

## Success Criteria

Release is successful when:
- ✅ App approved and live on both stores
- ✅ No critical issues found in first 24 hours
- ✅ Crash rate < 0.1%
- ✅ User rating stable or improving
- ✅ All critical features working
- ✅ No data loss reported
- ✅ No security issues detected
- ✅ Support can handle user volume

---

**Last Updated:** [Date]
**Next Release Target:** [Date]
**Release Manager:** [Name]
