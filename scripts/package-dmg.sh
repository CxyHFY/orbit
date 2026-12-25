#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_DIR="$(cd "$SCRIPT_DIR/.." && pwd)"
STAGE_DIR="$PROJECT_DIR/build/release.noindex"
STAGE_APP="$STAGE_DIR/Orbit.app"
STAGE_CLI="$STAGE_DIR/orbit"
ARTIFACTS_DIR="$PROJECT_DIR/build/release-artifacts.noindex"
DMG_STAGE="$PROJECT_DIR/build/dmg-stage.noindex"

SKIP_BUILD=0
for arg in "$@"; do
  case "$arg" in
    --skip-build) SKIP_BUILD=1 ;;
    *)
      echo "Unknown option: $arg" >&2
      echo "Usage: $0 [--skip-build]" >&2
      exit 1
      ;;
  esac
done

if [[ -f "$PROJECT_DIR/VERSION" ]]; then
  APP_VERSION="$(tr -d '[:space:]' < "$PROJECT_DIR/VERSION")"
else
  APP_VERSION="1.0.0"
fi

if [[ "$SKIP_BUILD" -eq 0 ]]; then
  "$SCRIPT_DIR/build-app.sh"
fi

if [[ ! -d "$STAGE_APP" || ! -f "$STAGE_CLI" ]]; then
  echo "Error: built artifacts missing in $STAGE_DIR" >&2
  exit 1
fi

DMG_NAME="Orbit-${APP_VERSION}-arm64.dmg"
CLI_TARBALL_NAME="orbit-cli-${APP_VERSION}-arm64.tar.gz"
DMG_PATH="$ARTIFACTS_DIR/$DMG_NAME"
CLI_TARBALL_PATH="$ARTIFACTS_DIR/$CLI_TARBALL_NAME"

rm -rf "$ARTIFACTS_DIR" "$DMG_STAGE"
mkdir -p "$ARTIFACTS_DIR" "$DMG_STAGE"

echo "Staging DMG contents..."
ditto "$STAGE_APP" "$DMG_STAGE/Orbit.app"
ln -s /Applications "$DMG_STAGE/Applications"

echo "Creating $DMG_PATH..."
DMG_CREATED=0
for attempt in 1 2 3; do
  rm -f "$DMG_PATH"
  if hdiutil create \
    -volname "Orbit ${APP_VERSION}" \
    -srcfolder "$DMG_STAGE" \
    -ov \
    -format UDZO \
    "$DMG_PATH"; then
    DMG_CREATED=1
    break
  fi
  echo "hdiutil create failed (attempt ${attempt}/3), retrying in 3s..." >&2
  rm -f "$DMG_PATH"
  sleep 3
done
if [[ "$DMG_CREATED" -ne 1 ]]; then
  echo "Error: failed to create $DMG_PATH after 3 attempts" >&2
  exit 1
fi

echo "Verifying $DMG_PATH..."
hdiutil verify "$DMG_PATH"

echo "Packaging $CLI_TARBALL_PATH..."
tar -czf "$CLI_TARBALL_PATH" -C "$STAGE_DIR" orbit

echo "Generating SHA256SUMS.txt..."
(
  cd "$ARTIFACTS_DIR"
  shasum -a 256 "$DMG_NAME" "$CLI_TARBALL_NAME" > SHA256SUMS.txt
)

rm -rf "$DMG_STAGE"

echo "Release artifacts ready:"
ls -lh "$ARTIFACTS_DIR"
cat "$ARTIFACTS_DIR/SHA256SUMS.txt"
