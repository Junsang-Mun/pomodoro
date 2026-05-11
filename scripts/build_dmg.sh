#!/bin/zsh
set -euo pipefail

APP_NAME="pomodorotimer"
PROJECT_PATH="pomodorotimer.xcodeproj"
TARGET_NAME="pomodorotimer"
BUILD_DIR="build"
DIST_DIR="dist"
DMG_ROOT="${DIST_DIR}/dmg-root"
DERIVED_DATA_PATH="${BUILD_DIR}/DerivedData"
APP_PATH="${DERIVED_DATA_PATH}/Build/Products/Release/${APP_NAME}.app"
DMG_PATH="${DIST_DIR}/${APP_NAME}.dmg"

rm -rf "${BUILD_DIR}" "${DIST_DIR}"
mkdir -p "${DMG_ROOT}"

xcodebuild \
  -project "${PROJECT_PATH}" \
  -scheme "${TARGET_NAME}" \
  -configuration Release \
  -derivedDataPath "${DERIVED_DATA_PATH}" \
  build

cp -R "${APP_PATH}" "${DMG_ROOT}/"
ln -s /Applications "${DMG_ROOT}/Applications"

if ! hdiutil create \
  -volname "${APP_NAME}" \
  -srcfolder "${DMG_ROOT}" \
  -ov \
  -format UDZO \
  "${DMG_PATH}"
then
  echo "DMG creation failed. The built app is available at ${APP_PATH}."
  echo "If this happens inside a sandboxed runner, try this script from Terminal."
  exit 1
fi

echo "Created ${DMG_PATH}"
