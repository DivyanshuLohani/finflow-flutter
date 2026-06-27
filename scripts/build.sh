#!/bin/bash

# Usage:
#   ./auto_build.sh            → bump build number
#   ./auto_build.sh minor      → bump minor version
#   ./auto_build.sh major      → bump major version

set -e

FLAG=$1

# Read current version
VERSION_LINE=$(grep "^version:" pubspec.yaml)
VERSION=$(echo $VERSION_LINE | cut -d ' ' -f2)

VERSION_NAME=$(echo $VERSION | cut -d+ -f1)
BUILD_NUMBER=$(echo $VERSION | cut -d+ -f2)

IFS='.' read -r MAJOR MINOR PATCH <<< "$VERSION_NAME"

if [ "$FLAG" = "major" ]; then
  MAJOR=$((MAJOR + 1))
  MINOR=0
  PATCH=0
  BUILD_NUMBER=1
  echo "🔵 Major bump → $MAJOR.$MINOR.$PATCH+$BUILD_NUMBER"

elif [ "$FLAG" = "minor" ]; then
  MINOR=$((MINOR + 1))
  PATCH=0
  BUILD_NUMBER=1
  echo "🟢 Minor bump → $MAJOR.$MINOR.$PATCH+$BUILD_NUMBER"

else
  BUILD_NUMBER=$((BUILD_NUMBER + 1))
  echo "🟡 Build bump → $MAJOR.$MINOR.$PATCH+$BUILD_NUMBER"
fi

NEW_VERSION="$MAJOR.$MINOR.$PATCH+$BUILD_NUMBER"

# Update pubspec
sed -i '' "s/version: .*/version: $NEW_VERSION/" pubspec.yaml

echo "✓ Updated pubspec.yaml → version: $NEW_VERSION"
echo "🚀 Building APK..."

flutter build apk --dart-define=API_URL=https://finflow.divyanshulohani.xyz/api

echo "🎉 Build complete!"
