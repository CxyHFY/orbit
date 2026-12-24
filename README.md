<p align="center">
  <img src="assets/orbit-icon.png" width="112" height="112" alt="Orbit Icon" />
</p>

<h1 align="center">Orbit</h1>

<p align="center">
  <strong>Weightless Liquid Glass task, note, and Dynamic Notch Island HUD for Apple Silicon macOS.</strong>
</p>

<p align="center">
  <a href="README.md"><strong>English</strong></a> · <a href="README.zh-CN.md">简体中文</a> · <a href="docs/USER_GUIDE.zh-CN.md">使用手册</a>
</p>

<p align="center">
  <a href="https://github.com/CxyHFY/orbit/releases/tag/v1.0.0"><img src="https://img.shields.io/badge/release-v1.0.0-0A84FF?style=flat-square" alt="Release v1.0.0" /></a>
  <img src="https://img.shields.io/badge/macOS-14.0%2B%20%7C%20Apple%20Silicon-111827?style=flat-square&logo=apple&logoColor=white" alt="macOS 14+ Apple Silicon" />
  <img src="https://img.shields.io/badge/Swift-6.0-F05138?style=flat-square&logo=swift&logoColor=white" alt="Swift 6.0" />
  <img src="https://img.shields.io/badge/dependencies-0-10B981?style=flat-square" alt="Zero Dependencies" />
  <a href="LICENSE"><img src="https://img.shields.io/badge/license-MIT-6366F1?style=flat-square" alt="MIT License" /></a>
</p>

---

**Orbit** is a native menu bar and floating HUD built for engineers and AI-assisted builders who live inside terminals, editors, and full-screen spaces. No Electron, no Chromium, no cloud sync lock-in, and zero third-party SwiftPM dependencies — pure **Swift 6 + SwiftUI + AppKit + Carbon + ServiceManagement**.

## Highlights

- **Zero Space Switching (`⌥ Space`)** — Non-activating borderless `NSPanel` (`[.canJoinAllSpaces, .fullScreenAuxiliary]`) floats effortlessly above full-screen apps without pulling you out of your Space.
- **Native Liquid Glass (Cross-SDK)** — Dynamically loads `NSGlassEffectView` at runtime on macOS 26+ (interactive feedback on macOS 27+) and gracefully falls back to `NSVisualEffectView` on macOS 14–15. Switch between System, Porcelain Light, and Obsidian Dark themes plus Regular / Clear glass density.
- **Dynamic Notch Island** — Hardware-aware docking to MacBook Air & Pro notches with instant magnetic peek, hover expansion, quick capture input, native drag-and-drop shelf (files, links, text), and instant collapse the moment your cursor leaves the black notch region.
- **Draggable Multipurpose Capsule (`⌘⇧P`)** — Compact porcelain/obsidian pill you can drag anywhere on screen without misfiring buttons, giving one-click access to Orbit, Scratchpad, silent clipboard capture, and focus controls.
- **Omnibar Smart Parsing** — Supports both English and Chinese, half-width & full-width punctuation (`!`/`！`, `@`/`＠`, `#`/`＃`), and no-space directives (`!1@now#api` or `修改材料！！@现在`).
- **Context Gravity** — GUI captures record the frontmost app/window badge; CLI captures detect your active Git `repo@branch` directly from `.git/HEAD`.
- **Pure Markdown Scratchpad (`⌘3`)** — Full-width monospace editor with smart-quote/dash substitution disabled, multi-tab management, double-click tab rename, send selection/current line to Focus tasks, and live line/char counters.
- **Local-First Markdown Vault & Live CLI (`orbit`)** — Atomic writes to `~/.orbit/orbit.json` automatically mirror to `tasks.md`, `scratch/*.md`, and `daily/YYYY-MM-DD.md`, synced live with the desktop app over `DistributedNotificationCenter`.
- **5 Built-in Languages** — Simplified Chinese (default), Traditional Chinese, English, Japanese, and Korean with instant zero-restart switching.

## Privacy & Permissions Promise

- **Zero telemetry, zero accounts, zero network calls** — Your data never leaves `~/.orbit` (overrideable via `ORBIT_VAULT_DIR`).
- **Zero Accessibility or Screen Recording prompts** — Global hotkeys use native Carbon APIs; context detection uses standard AppKit workspace metadata and local `.git/HEAD` reads.
- **Zero third-party dependencies** — Every line of Orbit compiles directly from Apple system frameworks.

## Installation (Apple Silicon)

### Option 1: Download DMG (Recommended)

1. Grab `Orbit-1.0.0-arm64.dmg` (and optional `SHA256SUMS.txt`) from [GitHub Releases](https://github.com/CxyHFY/orbit/releases/tag/v1.0.0).
2. Drag **Orbit.app** into `/Applications`.
3. Because v1.0.0 is ad-hoc signed (not yet notarized with a paid Apple Developer ID), remove the quarantine flag once before launching:

```bash
xattr -cr /Applications/Orbit.app
open -a Orbit
```

4. Optionally install the bundled `orbit` CLI to `~/.local/bin/orbit` with one click from **Orbit Settings (`⌘,`) → Install CLI**.

### Option 2: Build from Source

Requires macOS 14.0+ on Apple Silicon and Xcode 16+ (or Swift 6.0+ Command Line Tools):

```bash
git clone https://github.com/CxyHFY/orbit.git
cd orbit
./scripts/test.sh
./scripts/build-app.sh
./scripts/install.sh
open -a Orbit
```

> Make sure `~/.local/bin` is on your `PATH` to invoke `orbit` anywhere in your terminal.

## Keyboard Shortcuts

| Shortcut | Action |
|---|---|
| `⌥ Space` | Summon / hide Orbit HUD (configurable in Settings) |
| `⌥⇧ Space` | Silently capture clipboard into Stream |
| `⌘K` | Command Palette (search tasks, switch language, toggle Notch Island) |
| `⌘1` – `⌘4` | Switch tabs: Focus / Stream / Scratch / Log |
| `⌘⇧P` | Show / hide floating multipurpose capsule |
| `⌘,` | Open Settings |
| `⌘N` | Focus Omnibar input |
| `Esc` | Close active overlay or hide HUD |

## Omnibar Syntax

- **Task (default):** `Fix OAuth refresh race !1 @now #auth`
- **Priority:** `!1` / `!!` / `!!!` (Urgent, also full-width `！`), `!2` (Medium), `!3` (Low). Lone `!` / `！` at the end of normal sentences is preserved.
- **Schedule / Bucket:**
  - `@now`, `@focus`, `@现在`, `@专注` — Today + start focus immediately
  - `@today`, `@今天` — Today (due today)
  - `@tmr`, `@tomorrow`, `@明天` — Today (due tomorrow)
  - `@后天` — Today (due in 2 days)
  - `@float`, `@later`, `@inbox`, `@稍后`, `@浮流` — Park in Float
- **Tags:** `#tag` or `＃标签` (works without spaces in CJK text; skips URL fragments and 6-digit hex colors)
- **Snippet:** `$ docker compose logs -f api #ops`, fenced ```` ``` ````, inline `` `cmd` ``, or `code:` / `cmd:` / `snip:` / `代码：`
- **Note:** `. Rotate staging certs @float #infra` or `note:` / `笔记：`

## Terminal Companion (`orbit`)

```bash
orbit add "Investigate retry backoff !1 @now #net"
orbit note "Staging Redis uses DB 3"
pbpaste | orbit note
orbit snip "git status -sb"
orbit ls --all
orbit focus <id-or-title>
orbit done <id-or-title>
orbit standup | pbcopy
orbit lang              # Show current language
orbit lang en           # Switch: zh-Hans | zh-Hant | en | ja | ko
orbit path              # Print ~/.orbit directory
orbit --version         # Print CLI version
```

## Local Vault Layout

```text
~/.orbit/
├── orbit.json          # Atomic source of truth
├── tasks.md            # Auto-mirrored task list
├── scratch/
│   └── *.md            # One Markdown file per scratchpad tab
└── daily/
    └── YYYY-MM-DD.md   # Daily standup & focus log
```

## Contributing

See [CONTRIBUTING.md](CONTRIBUTING.md) for local development instructions and guidelines. Bug reports and PRs are welcome!

## License

Released under the [MIT License](LICENSE). Copyright (c) 2026 CxyHFY.
