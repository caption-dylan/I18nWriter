#!/bin/bash
set -euo pipefail

PROJECT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$PROJECT_DIR"

APP_NAME="I18nWriter"
DIST_DIR="$PROJECT_DIR/Dist"
VOL_NAME="$APP_NAME"

mkdir -p "$DIST_DIR"
WORK_DIR="$(mktemp -d "$DIST_DIR/.packaging.XXXXXX")"
APP_BUNDLE="$WORK_DIR/$APP_NAME.app"
BUILD_DIR="$WORK_DIR/build"
STAGING="$WORK_DIR/dmg_staging"
TEMP_DMG="$WORK_DIR/temp.dmg"
MOUNT_POINT="$WORK_DIR/mount"
DMG_PATH="$WORK_DIR/$APP_NAME.dmg"
ZIP_PATH="$WORK_DIR/$APP_NAME.zip"
ICON_SCRIPT="$WORK_DIR/icon.r"
MOUNTED=0

cleanup() {
    local status=$?
    trap - EXIT
    if [[ "$MOUNTED" == 1 ]]; then
        if ! hdiutil detach "$MOUNT_POINT" -force; then
            echo "Unable to detach the packaging volume; retained $WORK_DIR" >&2
            exit 1
        fi
    fi
    rm -rf "$WORK_DIR"
    exit "$status"
}
trap cleanup EXIT
trap 'exit 130' INT
trap 'exit 143' TERM

mkdir -p "$WORK_DIR/tmp"
export TMPDIR="$WORK_DIR/tmp/"

echo "===================================="
echo "Build Release"
echo "===================================="
# An isolated scratch path prevents stale PCH/module caches after moving the project.
swift build --scratch-path "$BUILD_DIR" -c release
BIN_DIR="$(swift build --scratch-path "$BUILD_DIR" -c release --show-bin-path)"

echo "===================================="
echo "Assembling .app"
echo "===================================="
mkdir -p "$APP_BUNDLE/Contents/"{MacOS,Resources}
cp "$BIN_DIR/$APP_NAME" "$APP_BUNDLE/Contents/MacOS/"
cp "$PROJECT_DIR/AppIcon.icns" "$APP_BUNDLE/Contents/Resources/"
cp "$PROJECT_DIR/Info.plist" "$APP_BUNDLE/Contents/"
chmod +x "$APP_BUNDLE/Contents/MacOS/$APP_NAME"

echo "===================================="
echo "No Code Signing (Required)"
echo "===================================="
# 不要 codesign，不要 ad-hoc，不要 deep

echo "===================================="
echo "Prepare DMG Staging"
echo "===================================="
mkdir -p "$STAGING" "$MOUNT_POINT"
cp -R "$APP_BUNDLE" "$STAGING/"
ln -s /Applications "$STAGING/Applications"

cp "$PROJECT_DIR/AppIcon.icns" "$STAGING/.VolumeIcon.icns"
/usr/bin/SetFile -c icnC "$STAGING/.VolumeIcon.icns"
/usr/bin/SetFile -a V "$STAGING/.VolumeIcon.icns"

echo "===================================="
echo "Create and Mount Temp DMG"
echo "===================================="
hdiutil create \
  -srcfolder "$STAGING" \
  -volname "$VOL_NAME" \
  -fs HFS+ \
  -format UDRW \
  "$TEMP_DMG"

hdiutil attach "$TEMP_DMG" -readwrite -noverify -noautoopen -mountpoint "$MOUNT_POINT"
MOUNTED=1
sleep 3

echo "===================================="
echo "Apply Finder Layout"
echo "===================================="
osascript - "$MOUNT_POINT" "$APP_NAME" <<'APPLESCRIPT'
on run argv
    set mountAlias to (POSIX file (item 1 of argv)) as alias
    set appBundleName to (item 2 of argv) & ".app"
    tell application "Finder"
        tell folder mountAlias
            open
            delay 0.5

            set current view of container window to icon view
            set toolbar visible of container window to false
            set statusbar visible of container window to false

            set the bounds of container window to {400, 200, 850, 480}

            set viewOptions to the icon view options of container window
            set icon size of viewOptions to 110
            set text size of viewOptions to 12
            set arrangement of viewOptions to not arranged

            set position of item appBundleName of container window to {110, 110}
            set position of item "Applications" of container window to {330, 110}

            update without registering applications
            delay 1
            close
        end tell
    end tell
end run
APPLESCRIPT

echo "===================================="
echo "Finalize DMG"
echo "===================================="
hdiutil detach "$MOUNT_POINT" -force
MOUNTED=0

hdiutil convert "$TEMP_DMG" \
  -format UDZO \
  -imagekey zlib-level=9 \
  -o "$DMG_PATH"

echo "===================================="
echo "Set DMG Icon"
echo "===================================="
# Rez resolves the resource payload relative to its input/search directory.
# Keep the resource script and its icon together and run from that directory.
cp "$PROJECT_DIR/AppIcon.icns" "$WORK_DIR/AppIcon.icns"
printf '%s\n' 'read '"'"'icns'"'"' (-16455) "AppIcon.icns";' > "$ICON_SCRIPT"
(
    cd "$WORK_DIR"
    /usr/bin/Rez -append "icon.r" -o "$APP_NAME.dmg"
)
/usr/bin/SetFile -a C "$DMG_PATH"

echo "===================================="
echo "Create ZIP"
echo "===================================="
(
    cd "$WORK_DIR"
    zip -qry "$ZIP_PATH" "$APP_NAME.app"
)

echo "===================================="
echo "Publish Artifacts"
echo "===================================="
# Do not replace a previous successful build until the new archives are ready.
rm -rf "$DIST_DIR/$APP_NAME.app"
mv "$APP_BUNDLE" "$DIST_DIR/$APP_NAME.app"
mv -f "$DMG_PATH" "$DIST_DIR/$APP_NAME.dmg"
mv -f "$ZIP_PATH" "$DIST_DIR/$APP_NAME.zip"

# Remove the known generated bundle left at the root by the old packaging script.
rm -rf "$PROJECT_DIR/$APP_NAME.app"

echo "===================================="
echo "Done (No Signing)"
echo "Artifacts in $DIST_DIR/"
echo "===================================="
