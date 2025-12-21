#!/usr/bin/env bash
set -e

cd ~/MOVE

if [ -f .env ]; then
    source .env
else
    echo "✗ Error: .env file not found"
    exit 1
fi

BUILD_DIR="build"
ARCHIVE_PATH="$BUILD_DIR/MOVE.xcarchive"
STAGING_DMG="$BUILD_DIR/MOVE-staging.dmg"
PRODUCTION_DMG="$BUILD_DIR/MOVE.dmg"
VOLUME_NAME="MOVE"
MOUNT_POINT="/Volumes/$VOLUME_NAME"

echo "═══════════════════════════════════════════════════════════════"
echo "  MOVE Deployment Script"
echo "═══════════════════════════════════════════════════════════════"

# Step 0: Get version and build numbers
CURRENT_VERSION=$(/usr/libexec/PlistBuddy -c "Print CFBundleShortVersionString" MOVE/Info.plist 2>/dev/null || echo "unknown")
CURRENT_BUILD=$(/usr/libexec/PlistBuddy -c "Print CFBundleVersion" MOVE/Info.plist 2>/dev/null || echo "1")
echo ""
echo "Current version: $CURRENT_VERSION (build $CURRENT_BUILD)"
read -p "Enter new version number (or press Enter to keep $CURRENT_VERSION): " NEW_VERSION
read -p "Enter new build number (or press Enter to keep $CURRENT_BUILD): " NEW_BUILD

if [ -z "$NEW_VERSION" ]; then
    NEW_VERSION="$CURRENT_VERSION"
fi

if [ -z "$NEW_BUILD" ]; then
    NEW_BUILD="$CURRENT_BUILD"
fi

echo "Building version: $NEW_VERSION (build $NEW_BUILD)"

# Update version in all locations
echo ""
echo "▶ Updating version to $NEW_VERSION (build $NEW_BUILD)..."

# Update Info.plist
/usr/libexec/PlistBuddy -c "Set :CFBundleShortVersionString $NEW_VERSION" MOVE/Info.plist
/usr/libexec/PlistBuddy -c "Set :CFBundleVersion $NEW_BUILD" MOVE/Info.plist

# Update project.pbxproj (MARKETING_VERSION and CURRENT_PROJECT_VERSION)
sed -i '' "s/MARKETING_VERSION = [^;]*;/MARKETING_VERSION = $NEW_VERSION;/g" MOVE.xcodeproj/project.pbxproj
sed -i '' "s/CURRENT_PROJECT_VERSION = [^;]*;/CURRENT_PROJECT_VERSION = $NEW_BUILD;/g" MOVE.xcodeproj/project.pbxproj

# Update storyboard version label
sed -i '' "s/title=\"v[^\"]*\"/title=\"v$NEW_VERSION\"/g" MOVE/Base.lproj/Main.storyboard

echo "✓ Version updated to $NEW_VERSION (build $NEW_BUILD)"

# Step 1: Build for release
echo ""
echo "▶ Step 1: Building release archive..."
xcodebuild -project MOVE.xcodeproj -scheme MOVE -configuration Release -archivePath "$ARCHIVE_PATH" archive

if [ ! -d "$ARCHIVE_PATH/Products/Applications/MOVE.app" ]; then
    echo "✗ Error: Build failed - MOVE.app not found in archive"
    exit 1
fi
echo "✓ Build succeeded"

# Step 2: Mount staging DMG and update app
echo ""
echo "▶ Step 2: Updating staging DMG..."

if [ ! -f "$STAGING_DMG" ]; then
    echo "✗ Error: Staging DMG not found at $STAGING_DMG"
    echo "  Please create a staging DMG with your background first."
    exit 1
fi

# Unmount if already mounted
if [ -d "$MOUNT_POINT" ]; then
    echo "  Unmounting existing volume..."
    hdiutil detach "$MOUNT_POINT" -quiet 2>/dev/null || true
    sleep 1
fi

echo "  Mounting staging DMG..."
hdiutil attach "$STAGING_DMG" -quiet

if [ ! -d "$MOUNT_POINT" ]; then
    echo "✗ Error: Failed to mount staging DMG"
    exit 1
fi

# Remove old app if it exists
if [ -d "$MOUNT_POINT/MOVE.app" ]; then
    echo "  Removing old app..."
    rm -rf "$MOUNT_POINT/MOVE.app"
fi

echo "  Copying new app..."
cp -R "$ARCHIVE_PATH/Products/Applications/MOVE.app" "$MOUNT_POINT/"

echo "  Unmounting staging DMG..."
sync
hdiutil detach "$MOUNT_POINT" -quiet
echo "✓ Staging DMG updated"

# Step 3: Create production DMG
echo ""
echo "▶ Step 3: Creating production DMG..."

if [ -f "$PRODUCTION_DMG" ]; then
    echo "  Removing old production DMG..."
    rm -f "$PRODUCTION_DMG"
fi

hdiutil convert "$STAGING_DMG" -format UDZO -imagekey zlib-level=9 -o "$PRODUCTION_DMG" -quiet
echo "✓ Production DMG created"

# Step 4: Submit for notarization
echo ""
echo "▶ Step 4: Submitting for notarization..."
echo "  This may take a few minutes..."
echo ""

xcrun notarytool submit "$PRODUCTION_DMG" \
    --apple-id "$APPLE_ID" \
    --team-id "$TEAM_ID" \
    --password "$APP_PASSWORD" \
    --wait

echo ""
echo "═══════════════════════════════════════════════════════════════"
echo "  ✓ Deployment complete!"
echo "  Production DMG: $PRODUCTION_DMG"
echo "═══════════════════════════════════════════════════════════════"
