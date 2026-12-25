#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_DIR="$(cd "$SCRIPT_DIR/.." && pwd)"
BUILD_DIR="$PROJECT_DIR/build"
# Stage inside *.noindex so macOS Spotlight skips the build copy (only /Applications/Orbit.app is indexed)
STAGE_DIR="$BUILD_DIR/release.noindex"
APP_BUNDLE="$STAGE_DIR/Orbit.app"
CONTENTS="$APP_BUNDLE/Contents"
MACOS_DIR="$CONTENTS/MacOS"
RESOURCES_DIR="$CONTENTS/Resources"

cd "$PROJECT_DIR"

if [[ -f "$PROJECT_DIR/VERSION" ]]; then
  APP_VERSION="$(tr -d '[:space:]' < "$PROJECT_DIR/VERSION")"
else
  APP_VERSION="1.0.0"
fi
BUNDLE_ID="io.github.cxyhfy.orbit"

# Prefer MacOSX26.5.sdk only when CommandLineTools ships macOS 27 SDK without SwiftUIMacros plugin
SDK_ARGS=()
ACTIVE_DEV_DIR="$(xcode-select -p 2>/dev/null || true)"
SDK_26="/Library/Developer/CommandLineTools/SDKs/MacOSX26.5.sdk"
if [[ "$ACTIVE_DEV_DIR" == "/Library/Developer/CommandLineTools" && -d "$SDK_26" ]]; then
  export SDKROOT="$SDK_26"
  SDK_ARGS=(--sdk "$SDKROOT")
  echo "Using SDK: $SDKROOT"
fi

echo "Building Orbit v${APP_VERSION} (release, arm64)..."
swift build -c release --arch arm64 ${SDK_ARGS[@]+"${SDK_ARGS[@]}"}

BIN_DIR="$(swift build -c release --arch arm64 ${SDK_ARGS[@]+"${SDK_ARGS[@]}"} --show-bin-path)"
echo "Binary output: $BIN_DIR"

echo "Generating Orbit.icns..."
mkdir -p "$BUILD_DIR"
ICONSET_DIR="$BUILD_DIR/Orbit.iconset"
swift "$SCRIPT_DIR/generate-icon.swift" "$ICONSET_DIR"
iconutil -c icns "$ICONSET_DIR" -o "$BUILD_DIR/Orbit.icns"

# Remove legacy unexcluded dist/Orbit.app so Spotlight never indexes two copies
if [[ -d "$PROJECT_DIR/dist" ]]; then
  echo "Removing legacy $PROJECT_DIR/dist to avoid duplicate Spotlight entries..."
  rm -rf "$PROJECT_DIR/dist"
fi

echo "Assembling $APP_BUNDLE..."
rm -rf "$STAGE_DIR"
HELPERS_DIR="$CONTENTS/Helpers"
mkdir -p "$MACOS_DIR" "$HELPERS_DIR" "$RESOURCES_DIR"

cp "$BIN_DIR/OrbitApp" "$MACOS_DIR/OrbitApp"
chmod +x "$MACOS_DIR/OrbitApp"
cp "$BIN_DIR/orbit" "$HELPERS_DIR/orbit"
chmod +x "$HELPERS_DIR/orbit"
cp "$BIN_DIR/orbit" "$STAGE_DIR/orbit"
chmod +x "$STAGE_DIR/orbit"
cp "$BUILD_DIR/Orbit.icns" "$RESOURCES_DIR/Orbit.icns"

cat > "$CONTENTS/Info.plist" << EOF
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
    <key>CFBundleDevelopmentRegion</key>
    <string>zh_CN</string>
    <key>CFBundleLocalizations</key>
    <array>
        <string>zh-Hans</string>
        <string>zh-Hant</string>
        <string>en</string>
        <string>ja</string>
        <string>ko</string>
    </array>
    <key>CFBundleExecutable</key>
    <string>OrbitApp</string>
    <key>CFBundleIconFile</key>
    <string>Orbit</string>
    <key>CFBundleIdentifier</key>
    <string>${BUNDLE_ID}</string>
    <key>CFBundleInfoDictionaryVersion</key>
    <string>6.0</string>
    <key>CFBundleName</key>
    <string>Orbit</string>
    <key>CFBundleDisplayName</key>
    <string>Orbit</string>
    <key>CFBundlePackageType</key>
    <string>APPL</string>
    <key>CFBundleShortVersionString</key>
    <string>${APP_VERSION}</string>
    <key>CFBundleVersion</key>
    <string>1</string>
    <key>LSMinimumSystemVersion</key>
    <string>14.0</string>
    <key>LSArchitecturePriority</key>
    <array>
        <string>arm64</string>
    </array>
    <key>LSUIElement</key>
    <true/>
    <key>NSHighResolutionCapable</key>
    <true/>
    <key>NSSupportsAutomaticTermination</key>
    <false/>
</dict>
</plist>
EOF

plutil -lint "$CONTENTS/Info.plist"

echo "Ad-hoc signing $APP_BUNDLE..."
codesign --force --deep --sign - "$APP_BUNDLE"
codesign --verify --deep --strict "$APP_BUNDLE"

echo "Verifying arm64 architecture..."
for bin in "$MACOS_DIR/OrbitApp" "$HELPERS_DIR/orbit"; do
  ARCHS="$(lipo -archs "$bin")"
  echo "  $(basename "$bin"): $ARCHS"
  if [[ " $ARCHS " != *" arm64 "* ]]; then
    echo "Error: expected arm64 architecture in $bin (found: $ARCHS)" >&2
    exit 1
  fi
done

echo "Done!"
echo "  Version: ${APP_VERSION}"
echo "  Bundle ID: ${BUNDLE_ID}"
echo "  App (Spotlight-excluded staging): $APP_BUNDLE"
echo "  CLI: $STAGE_DIR/orbit"
