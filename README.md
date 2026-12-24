<h1 align="center">Orbit</h1>

<p align="center">
  <strong>Press ⌥ Space to capture tasks and notes without leaving your editor.</strong>
</p>

<p align="center">
  <a href="https://github.com/CxyHFY/orbit/releases/tag/v1.0.0"><img src="https://img.shields.io/badge/release-v1.0.0-0A84FF?style=flat-square" alt="Release v1.0.0" /></a>
  <img src="https://img.shields.io/badge/macOS-14.0%2B%20%7C%20Apple%20Silicon-111827?style=flat-square&logo=apple&logoColor=white" alt="macOS 14+ Apple Silicon" />
  <img src="https://img.shields.io/badge/Swift-6.0-F05138?style=flat-square&logo=swift&logoColor=white" alt="Swift 6.0" />
  <img src="https://img.shields.io/badge/dependencies-0-10B981?style=flat-square" alt="Zero Dependencies" />
  <a href="LICENSE"><img src="https://img.shields.io/badge/license-MIT-6366F1?style=flat-square" alt="MIT License" /></a>
</p>

<p align="center">
  <a href="https://github.com/CxyHFY/orbit/releases/tag/v1.0.0"><strong>Download for Mac</strong></a> · <a href="#installation-apple-silicon">Install</a> · <a href="README.zh-CN.md">简体中文</a> · <a href="docs/USER_GUIDE.zh-CN.md">中文手册</a>
</p>

![Orbit parses “Fix search timeouts !1 @now #api” and starts a 25-minute focus timer on Return](assets/readme/en/capture.gif)

Orbit lives in the macOS menu bar and saves your tasks and notes as local Markdown files.

In Xcode or Terminal, press `⌥ Space`, type `Fix search timeouts !1 @now #api`, and hit Return. Orbit marks the task **P1**, tags it `#api`, and starts the default **25-minute** focus timer.

## Keep the timer in sight

Hover over the **Dynamic Notch Island** to see today's tasks, pause the timer, or save a note like `. Also happens on slow Wi-Fi #api`. Drop a link, text, or a file onto the notch to save it to Stream. For files, Orbit records the local path.

Press `⌘⇧P` in Orbit to show the **floating capsule**. Drag it beside your editor to keep the task and countdown visible after you hide the main window.

<p align="center">
  <img src="assets/readme/en/notch.gif" width="720" alt="A note about slow Wi-Fi is saved from the notch while the floating capsule keeps the task and timer visible" />
</p>

## From bug report to standup

<table>
  <tr>
    <td width="50%" valign="top">
      <p><strong>Focus</strong> · <kbd>⌘1</kbd></p>
      <p><a href="assets/readme/en/focus.webp"><img src="assets/readme/en/focus.webp" alt="Obsidian theme with an active search fix and a P2 task due tomorrow in the input preview" width="100%" /></a></p>
      <p>Plan tomorrow’s work while your timer runs.</p>
    </td>
    <td width="50%" valign="top">
      <p><strong>Stream</strong> · <kbd>⌘2</kbd></p>
      <p><a href="assets/readme/en/stream.webp"><img src="assets/readme/en/stream.webp" alt="A Swift test command and notes from Figma and Safari, with filters for source and tag" width="100%" /></a></p>
      <p>Find past commands by app, repo, or tag.</p>
    </td>
  </tr>
  <tr>
    <td width="50%" valign="top">
      <p><strong>Scratch</strong> · <kbd>⌘3</kbd></p>
      <p><a href="assets/readme/en/scratch.webp"><img src="assets/readme/en/scratch.webp" alt="A scratch tab with reproduction steps and a checklist for a search timeout" width="100%" /></a></p>
      <p>Turn a line of Markdown into a task.</p>
    </td>
    <td width="50%" valign="top">
      <p><strong>Log</strong> · <kbd>⌘4</kbd></p>
      <p><a href="assets/readme/en/log.webp"><img src="assets/readme/en/log.webp" alt="Daily log with three tasks completed and one hour and six minutes of focus time" width="100%" /></a></p>
      <p>Copy a standup with tasks and focus time.</p>
    </td>
  </tr>
</table>

## Highlights

- **Stay in your Space.** The floating window works over full-screen apps. Orbit understands English and Chinese directives, including compact forms like `Fix search !1@now#api`.
- **Remember the source.** Orbit can attach the active app and its window title when available. Add a task from a Git checkout with the `orbit` CLI to attach `repo@branch`.
- **Native glass.** Orbit uses Liquid Glass on macOS 26+ and system visual effects on macOS 14–15. Follow the system appearance or choose Porcelain or Obsidian, with Regular or Clear glass.
- **Five languages.** Switch between Simplified Chinese (default), Traditional Chinese, English, Japanese, and Korean without restarting.

## Data and privacy

Orbit is built with Swift 6, SwiftUI, and AppKit, with zero third-party dependencies. It works offline without an account or telemetry. Global shortcuts require no Accessibility or Screen Recording permissions.

The desktop app and CLI share `~/.orbit/orbit.json`. Add a task in Terminal and it appears in Orbit. Orbit writes Markdown copies of tasks, scratch tabs, and daily logs to the [local vault](#local-vault-layout). Set `ORBIT_VAULT_DIR` to use another folder.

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
