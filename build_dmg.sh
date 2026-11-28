#!/bin/bash
set -e

APP_NAME="I18nWriter"
APP_BUNDLE="${APP_NAME}.app"
DMG_NAME="${APP_NAME}.dmg"
VOL_NAME="${APP_NAME}"
DIST_DIR="Dist"
STAGING="dmg_staging"

echo "===================================="
echo "Build Release"
echo "===================================="
rm -rf .build/release/${APP_NAME}
swift build -c release

echo "===================================="
echo "Assembling .app"
echo "===================================="
rm -rf ${APP_BUNDLE}
mkdir -p ${APP_BUNDLE}/Contents/{MacOS,Resources}

cp .build/release/${APP_NAME} ${APP_BUNDLE}/Contents/MacOS/
cp AppIcon.icns ${APP_BUNDLE}/Contents/Resources/
cp Info.plist ${APP_BUNDLE}/Contents/
chmod +x ${APP_BUNDLE}/Contents/MacOS/${APP_NAME}

echo "===================================="
echo "⚠️ No Code Signing (Required)"
echo "===================================="
# 不要 codesign
# 不要 ad-hoc
# 不要 deep

echo "===================================="
echo "Cleanup Old DMG"
echo "===================================="
hdiutil detach /Volumes/${VOL_NAME} -force 2>/dev/null || true
rm -rf temp.dmg ${STAGING} ${DMG_NAME}

echo "===================================="
echo "Prepare DMG Staging"
echo "===================================="
mkdir -p ${STAGING}
cp -R ${APP_BUNDLE} ${STAGING}/
ln -s /Applications ${STAGING}/Applications

echo "===================================="
echo "Set Volume Icon"
echo "===================================="
cp AppIcon.icns ${STAGING}/.VolumeIcon.icns
/usr/bin/SetFile -c icnC ${STAGING}/.VolumeIcon.icns
/usr/bin/SetFile -a V ${STAGING}/.VolumeIcon.icns

echo "===================================="
echo "Create Temp DMG"
echo "===================================="
hdiutil create \
  -srcfolder ${STAGING} \
  -volname "${VOL_NAME}" \
  -fs HFS+ \
  -format UDRW \
  temp.dmg

echo "===================================="
echo "Mount DMG"
echo "===================================="
hdiutil attach temp.dmg -readwrite -noverify -noautoopen
sleep 3

echo "===================================="
echo "Apply Finder Layout"
echo "===================================="
osascript <<EOF
tell application "Finder"
    tell disk "${VOL_NAME}"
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

        set position of item "${APP_NAME}.app" of container window to {110, 110}
        set position of item "Applications" of container window to {330, 110}

        update without registering applications
        delay 1
        close
    end tell
end tell
EOF

echo "===================================="
echo "Finalize DMG"
echo "===================================="
hdiutil detach /Volumes/${VOL_NAME} -force

hdiutil convert temp.dmg \
  -format UDZO \
  -imagekey zlib-level=9 \
  -o ${DMG_NAME}

rm temp.dmg
rm -rf ${STAGING}

echo "===================================="
echo "Set DMG Icon"
echo "===================================="
echo "read 'icns' (-16455) \"AppIcon.icns\";" > icon.r
/usr/bin/Rez -append icon.r -o ${DMG_NAME}
/usr/bin/SetFile -a C ${DMG_NAME}
rm icon.r

echo "===================================="
echo "Move Artifacts"
echo "===================================="
mkdir -p ${DIST_DIR}
mv ${DMG_NAME} ${DIST_DIR}/
rm -f "${DIST_DIR}/${APP_NAME}.zip"
zip -r ${DIST_DIR}/${APP_NAME}.zip ${APP_BUNDLE}

echo "===================================="
echo "Done (No Signing)"
echo "Artifacts in ${DIST_DIR}/"
echo "===================================="
