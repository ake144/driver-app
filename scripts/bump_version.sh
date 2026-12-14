#!/bin/bash

# Adulian Driver - Version Bump Utility
# Usage: ./scripts/bump_version.sh [major|minor|patch]
# Example: ./scripts/bump_version.sh minor

set -e

# Colors
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m'

PROJECT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
PUBSPEC="$PROJECT_DIR/pubspec.yaml"

# Get current version
CURRENT_VERSION=$(grep "^version:" "$PUBSPEC" | awk '{print $2}')
CURRENT_BUILD=$(grep "^version:" "$PUBSPEC" | awk -F'+' '{print $2}')

if [ -z "$CURRENT_VERSION" ]; then
    echo -e "${RED}Error: Could not read version from pubspec.yaml${NC}"
    exit 1
fi

# Parse version components
IFS='.' read -r MAJOR MINOR PATCH <<< "$CURRENT_VERSION"

# Determine new version
BUMP_TYPE=${1:-patch}

case $BUMP_TYPE in
    major)
        MAJOR=$((MAJOR + 1))
        MINOR=0
        PATCH=0
        NEW_BUILD=$((CURRENT_BUILD + 1))
        ;;
    minor)
        MINOR=$((MINOR + 1))
        PATCH=0
        NEW_BUILD=$((CURRENT_BUILD + 1))
        ;;
    patch)
        PATCH=$((PATCH + 1))
        NEW_BUILD=$((CURRENT_BUILD + 1))
        ;;
    *)
        echo -e "${RED}Error: Invalid bump type. Use major, minor, or patch${NC}"
        exit 1
        ;;
esac

NEW_VERSION="$MAJOR.$MINOR.$PATCH"
NEW_VERSION_STRING="$NEW_VERSION+$NEW_BUILD"

echo -e "${YELLOW}Version Bump${NC}"
echo "Current: $CURRENT_VERSION+$CURRENT_BUILD"
echo "New:     $NEW_VERSION_STRING"
echo ""

# Confirm
read -p "Continue? (y/n) " -n 1 -r
echo
if [[ ! $REPLY =~ ^[Yy]$ ]]; then
    echo "Cancelled"
    exit 0
fi

# Update pubspec.yaml
sed -i.bak "s/^version: .*/version: $NEW_VERSION_STRING/" "$PUBSPEC"
rm "$PUBSPEC.bak"

echo -e "${GREEN}✓ Updated pubspec.yaml${NC}"

# Git operations (optional)
if [ -d "$PROJECT_DIR/.git" ]; then
    read -p "Commit and tag this change? (y/n) " -n 1 -r
    echo
    if [[ $REPLY =~ ^[Yy]$ ]]; then
        cd "$PROJECT_DIR"
        git add pubspec.yaml
        git commit -m "chore: bump version to $NEW_VERSION"
        git tag -a "v$NEW_VERSION" -m "Release $NEW_VERSION"
        echo -e "${GREEN}✓ Created git tag v$NEW_VERSION${NC}"
        echo ""
        echo "Next steps:"
        echo "  git push"
        echo "  git push origin v$NEW_VERSION"
    fi
fi

echo -e "${GREEN}Version updated successfully!${NC}"
