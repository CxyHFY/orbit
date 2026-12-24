# Changelog

All notable changes to Orbit are documented in this file.

## [1.0.0] - 2026-12-25

### Added
- **Floating Liquid Glass HUD (`⌥ Space`)**: Non-activating borderless `NSPanel` across all macOS Spaces and full-screen apps with zero Accessibility permission prompts (Carbon hotkeys).
- **Cross-SDK Liquid Glass**: Runtime `NSGlassEffectView` lookup on macOS 26+ (interactive glass feedback on macOS 27+) with graceful `NSVisualEffectView` fallback on macOS 14–15.
- **Dynamic Notch Island**: Hardware-aware docking to MacBook Air/Pro notches with instant magnetic peek, smooth hover expansion, quick capture input, native drag-and-drop shelf (files, links, text), and instant collapse when leaving the black notch region.
- **Draggable Multipurpose Capsule (`⌘⇧P`)**: Porcelain/obsidian pill HUD that can be dragged anywhere without misfiring buttons, with quick access to Orbit, Scratchpad, silent clipboard capture, and focus timer controls.
- **Omnibar Smart Parsing**: Supports English and Chinese commands, full-width and half-width punctuation, no-space directives, priority tags, due dates, immediate focus (`@now` / `@现在`), tags, snippets (`$ `), and notes (`. `).
- **Pure Markdown Scratchpad (`⌘3`)**: Full-width monospace editor with smart-quote disabling, multi-tab management, double-click rename, selection/line promotion to Focus tasks, and live line/char statistics.
- **Local-First Vault & Live CLI (`orbit`)**: Atomic `~/.orbit/orbit.json` with automatic Markdown mirrors (`tasks.md`, `scratch/*.md`, `daily/YYYY-MM-DD.md`), `DistributedNotificationCenter` live sync, `orbit --version`, and one-click CLI installation from Settings.
- **5 Built-in Languages**: Simplified Chinese (default), Traditional Chinese, English, Japanese, and Korean with live zero-restart switching.
- **Packaging & CI**: Single-source `VERSION` / `OrbitVersion`, `io.github.cxyhfy.orbit` bundle identifier, DMG + CLI tarball + `SHA256SUMS.txt` packaging script, and GitHub Actions CI/Release workflows.
