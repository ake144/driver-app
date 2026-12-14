#!/bin/bash

# Adulian Driver - Release Build Script
# Usage: ./scripts/build_release.sh [version] [platform]
# Example: ./scripts/build_release.sh 1.0.1 all
# Platforms: ios, android, all

set -e

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# Configuration
PROJECT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
BUILD_DIR="$PROJECT_DIR/build"
RELEASE_DIR="$PROJECT_DIR/releases"

# Arguments
VERSION=${1:-}
PLATFORM=${2:-all}
ENV=${3:-prod}

# Validate arguments
if [ -z "$VERSION" ]; then
    echo -e "${RED}Error: Version not provided${NC}"
    echo "Usage: ./scripts/build_release.sh <version> <platform> [env]"
    echo "Platforms: ios, android, all"
    echo "Environments: dev, staging, prod (default: prod)"
    exit 1
fi

if [[ ! "$VERSION" =~ ^[0-9]+\.[0-9]+\.[0-9]+$ ]]; then
    echo -e "${RED}Error: Invalid version format. Use semantic versioning (e.g., 1.0.0)${NC}"
    exit 1
fi

if [[ ! "$PLATFORM" =~ ^(ios|android|all)$ ]]; then
    echo -e "${RED}Error: Invalid platform. Use ios, android, or all${NC}"
    exit 1
fi

echo -e "${YELLOW}=== Adulian Driver Release Build ===${NC}"
echo "Version: $VERSION"
echo "Platform: $PLATFORM"
echo "Environment: $ENV"
echo ""

# Update version
echo -e "${YELLOW}Updating version...${NC}"
sed -i.bak "s/^version: .*/version: $VERSION/" "$PROJECT_DIR/pubspec.yaml"
rm "$PROJECT_DIR/pubspec.yaml.bak"
echo -e "${GREEN}✓ Version updated to $VERSION${NC}"

# Create releases directory
mkdir -p "$RELEASE_DIR/$VERSION"

# Clean build
echo -e "${YELLOW}Cleaning build artifacts...${NC}"
cd "$PROJECT_DIR"
flutter clean
flutter pub get

# Build iOS
if [ "$PLATFORM" = "ios" ] || [ "$PLATFORM" = "all" ]; then
    echo -e "${YELLOW}Building iOS release (IPA)...${NC}"
    flutter build ipa --release --dart-define=ENV=$ENV

    if [ -f "$BUILD_DIR/ios/ipa/Runner.ipa" ]; then
        cp "$BUILD_DIR/ios/ipa/Runner.ipa" "$RELEASE_DIR/$VERSION/adulian-driver-$VERSION.ipa"
        echo -e "${GREEN}✓ iOS IPA built: adulian-driver-$VERSION.ipa${NC}"
    fi
fi

# Build Android
if [ "$PLATFORM" = "android" ] || [ "$PLATFORM" = "all" ]; then
    echo -e "${YELLOW}Building Android release (AAB)...${NC}"
    flutter build appbundle --release --dart-define=ENV=$ENV

    if [ -f "$BUILD_DIR/app/outputs/bundle/release/app-release.aab" ]; then
        cp "$BUILD_DIR/app/outputs/bundle/release/app-release.aab" "$RELEASE_DIR/$VERSION/adulian-driver-$VERSION.aab"
        echo -e "${GREEN}✓ Android AAB built: adulian-driver-$VERSION.aab${NC}"
    fi

    # Optional: Also build APK for manual testing
    echo -e "${YELLOW}Building Android release (APK)...${NC}"
    flutter build apk --release --dart-define=ENV=$ENV

    if [ -f "$BUILD_DIR/app/outputs/apk/release/app-release.apk" ]; then
        cp "$BUILD_DIR/app/outputs/apk/release/app-release.apk" "$RELEASE_DIR/$VERSION/adulian-driver-$VERSION.apk"
        echo -e "${GREEN}✓ Android APK built: adulian-driver-$VERSION.apk${NC}"
    fi
fi

echo ""
echo -e "${GREEN}=== Build Complete ===${NC}"
echo "Release artifacts: $RELEASE_DIR/$VERSION/"
echo ""
echo "Next steps:"
echo "1. iOS: Upload adulian-driver-$VERSION.ipa to App Store Connect"
echo "2. Android: Upload adulian-driver-$VERSION.aab to Google Play Console"
echo "3. Create git tag: git tag -a v$VERSION -m 'Release $VERSION'"
echo "4. Push tag: git push origin v$VERSION"
