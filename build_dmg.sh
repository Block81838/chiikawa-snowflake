#!/bin/zsh
set -euo pipefail

APP_NAME="Snowflake"
APP_BUNDLE="${APP_NAME}.app"
DMG_NAME="${APP_NAME}.dmg"
VOL_NAME="Chiikawa Snowflake"
STAGING_DIR="dmg_staging"

if [ ! -d "${APP_BUNDLE}" ]; then
    echo "Error: ${APP_BUNDLE} not found. Run ./build_app.sh first."
    exit 1
fi

echo "Preparing staging folder..."
rm -rf "${STAGING_DIR}" "${DMG_NAME}"
mkdir -p "${STAGING_DIR}"
cp -R "${APP_BUNDLE}" "${STAGING_DIR}/"
ln -s /Applications "${STAGING_DIR}/Applications"

echo "Creating ${DMG_NAME}..."
hdiutil create \
    -volname "${VOL_NAME}" \
    -srcfolder "${STAGING_DIR}" \
    -ov -format UDZO \
    "${DMG_NAME}"

rm -rf "${STAGING_DIR}"
echo "Done! Created ${DMG_NAME}"
