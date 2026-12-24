# Contributing to Orbit

Thank you for your interest in contributing to Orbit!

## Requirements

- macOS 14.0+ on Apple Silicon (`arm64`)
- Xcode 16+ (or Swift 6.0+ toolchain)
- Zero third-party SwiftPM dependencies — please keep Orbit self-contained and pure native Swift/AppKit/SwiftUI.

## Local Development

```bash
# Run unit tests (Swift Testing)
./scripts/test.sh

# Build release app bundle & CLI into build/release.noindex/
./scripts/build-app.sh

# Package DMG, CLI tarball, and SHA256SUMS.txt
./scripts/package-dmg.sh
```

To launch a separate dev instance without touching your personal `~/.orbit` vault:

```bash
ORBIT_ALLOW_MULTIPLE_INSTANCES=1 \
ORBIT_VAULT_DIR=/tmp/orbit-dev \
./build/release.noindex/Orbit.app/Contents/MacOS/OrbitApp
```

## Guidelines

1. **Pure native & zero telemetry**: Do not add analytics SDKs, network calls, or external SwiftPM packages without discussing in an issue first.
2. **Permissions hygiene**: Avoid introducing Accessibility or Screen Recording prompts when public Carbon/AppKit APIs suffice.
3. **Localization**: Any new user-facing string belongs in `Sources/OrbitCore/Localization/OrbitStrings.swift` for all 5 supported languages (`zh-Hans`, `zh-Hant`, `en`, `ja`, `ko`).
4. **Tests**: Add Swift Testing coverage in `Tests/OrbitCoreTests/` for parsing, storage, localization, or formatting changes.
5. **Single source of version**: Update `VERSION` and `Sources/OrbitCore/OrbitVersion.swift` together when bumping releases.

## Submitting a Pull Request

1. Fork the repository and create a feature branch.
2. Keep changes focused and well-scoped.
3. Run `./scripts/test.sh` and `./scripts/build-app.sh` before opening a PR.
4. Fill out the PR template clearly (include screenshots or short clips for UI/Notch changes).
