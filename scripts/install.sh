#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_DIR="$(cd "$SCRIPT_DIR/.." && pwd)"
STAGE_DIR="$PROJECT_DIR/build/release.noindex"
STAGE_APP="$STAGE_DIR/Orbit.app"
STAGE_CLI="$STAGE_DIR/orbit"

if [[ ! -d "$STAGE_APP" || ! -f "$STAGE_CLI" ]]; then
  echo "Build artifacts missing. Running build-app.sh first..."
  "$SCRIPT_DIR/build-app.sh"
fi

# Ensure no legacy dist/Orbit.app remains for Spotlight to index
if [[ -d "$PROJECT_DIR/dist" ]]; then
  rm -rf "$PROJECT_DIR/dist"
fi

echo "Installing Orbit.app -> /Applications/Orbit.app"
rm -rf /Applications/Orbit.app
cp -R "$STAGE_APP" /Applications/Orbit.app

mkdir -p "$HOME/.local/bin"
BUNDLED_CLI="/Applications/Orbit.app/Contents/Helpers/orbit"
ln -sf "$BUNDLED_CLI" "$HOME/.local/bin/orbit"
echo "Linked CLI -> $HOME/.local/bin/orbit (points to $BUNDLED_CLI)"

if [[ ":$PATH:" != *":$HOME/.local/bin:"* ]]; then
  echo ""
  echo "Note: add ~/.local/bin to your PATH to call 'orbit' anywhere:"
  echo "  export PATH=\"\$HOME/.local/bin:\$PATH\""
fi

echo ""
echo "Done! Launch Orbit with: open -a Orbit"
echo "Toggle anytime with ⌥ Space. Enable Launch at Login in Orbit Settings (⌘,)."
