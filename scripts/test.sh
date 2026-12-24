#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_DIR="$(cd "$SCRIPT_DIR/.." && pwd)"
cd "$PROJECT_DIR"

ACTIVE_DEV_DIR="$(xcode-select -p 2>/dev/null || true)"
SDK_26="/Library/Developer/CommandLineTools/SDKs/MacOSX26.5.sdk"
TESTING_PLUGIN="/Library/Developer/CommandLineTools/usr/lib/swift/host/plugins/testing/libTestingMacros.dylib"

if [[ "$ACTIVE_DEV_DIR" == "/Library/Developer/CommandLineTools" && -d "$SDK_26" && -f "$TESTING_PLUGIN" ]]; then
  export SDKROOT="$SDK_26"
  exec swift test \
    --sdk "$SDK_26" \
    -Xswiftc -load-plugin-library \
    -Xswiftc "$TESTING_PLUGIN" \
    "$@"
else
  exec swift test "$@"
fi
