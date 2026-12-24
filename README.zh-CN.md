<p align="center">
  <img src="assets/orbit-icon.png" width="112" height="112" alt="Orbit Icon" />
</p>

<h1 align="center">Orbit（浮标）</h1>

<p align="center">
  <strong>专为 Apple Silicon macOS 打造的液态玻璃与灵动刘海任务/记事浮窗。</strong>
</p>

<p align="center">
  <a href="README.md">English</a> · <a href="README.zh-CN.md"><strong>简体中文</strong></a> · <a href="docs/USER_GUIDE.zh-CN.md">完整使用手册</a>
</p>

<p align="center">
  <a href="https://github.com/CxyHFY/orbit/releases/tag/v1.0.0"><img src="https://img.shields.io/badge/release-v1.0.0-0A84FF?style=flat-square" alt="Release v1.0.0" /></a>
  <img src="https://img.shields.io/badge/macOS-14.0%2B%20%7C%20Apple%20Silicon-111827?style=flat-square&logo=apple&logoColor=white" alt="macOS 14+ Apple Silicon" />
  <img src="https://img.shields.io/badge/Swift-6.0-F05138?style=flat-square&logo=swift&logoColor=white" alt="Swift 6.0" />
  <img src="https://img.shields.io/badge/依赖数-0-10B981?style=flat-square" alt="零外部依赖" />
  <a href="LICENSE"><img src="https://img.shields.io/badge/license-MIT-6366F1?style=flat-square" alt="MIT License" /></a>
</p>

---

**Orbit（浮标）** 是一款原生菜单栏与悬浮个人任务/记事工具，融合 **Apple Liquid Glass（液态玻璃）** 与 **Antigravity（失重专注流）** 设计语言。零 Electron、零 Chromium、零云端锁定、零第三方 SwiftPM 依赖，完全基于 **Swift 6 + SwiftUI + AppKit + Carbon + ServiceManagement** 构建。

## 核心亮点

- **零空间跳转唤出（`⌥ Space`）** — 非激活无边框 `NSPanel`（`[.canJoinAllSpaces, .fullScreenAuxiliary]`），可悬浮于任意全屏 IDE、终端、AI 编程工具与浏览器之上，不打断 macOS Space。
- **跨 SDK 原生 Liquid Glass** — macOS 26+ 运行时动态加载真实 `NSGlassEffectView`（macOS 27+ 自动开启交互式玻璃反馈），macOS 14–15 平滑回退 `NSVisualEffectView`。支持跟随系统 / 釉白玻璃 / 深空曜石及标准 / 通透密度切换。
- **灵动刘海（Dynamic Notch Island）** — 自动感知 MacBook Air / Pro 物理刘海，磁吸微探与平滑悬停展开，内置快速录入框、原生拖拽收纳（文件 / 链接 / 文本），光标离开黑框瞬间收起失焦。
- **可拖拽多功能悬浮胶囊（`⌘⇧P`）** — 釉白 / 曜石质感胶囊，按住任意位置即可平滑拖动而不误触按钮；集唤出主窗、草稿板、剪贴板静默收集与专注计时于一体。
- **双语免空格速记解析** — 支持中英文指令、半角/全角符号（`!`/`！`、`@`/`＠`、`#`/`＃`）以及无空格连写（如 `修改材料！！@现在`、`排查超时!2@明天#后端`）。
- **上下文引力（Context Gravity）** — GUI 捕获自动关联前台应用/窗口标题，CLI 捕获直接读取 `.git/HEAD` 记录 `repo@branch`。
- **纯净 Markdown 草稿板（`⌘3`）** — 全宽等宽编辑区（禁用破坏代码的智能引号与破折号），支持多标签、双击重命名、选中行一键转为任务、实时行数/字数统计。
- **本地优先仓库与实时 CLI（`orbit`）** — 原子写入 `~/.orbit/orbit.json` 时同步镜像 `tasks.md`、`scratch/*.md`、`daily/YYYY-MM-DD.md`，并通过 `DistributedNotificationCenter` 与桌面端实时双向同步。
- **5 种主流语言零重启切换** — 简体中文（默认）、繁體中文、English、日本語、한국어。

## 隐私与权限承诺

- **零遥测、零账号、零联网** — 所有数据仅保存在本机 `~/.orbit`（可通过环境变量 `ORBIT_VAULT_DIR` 自定义）。
- **零辅助功能 / 录屏权限弹窗** — 全局快捷键走原生 Carbon API；上下文识别仅使用系统公开工作区信息与本地 `.git/HEAD`。
- **零第三方依赖** — 完全依赖苹果系统框架编译，体积轻盈、审计透明。

## 安装方式（Apple Silicon）

### 方式一：下载 DMG 安装（推荐）

1. 前往 [GitHub Releases](https://github.com/CxyHFY/orbit/releases/tag/v1.0.0) 下载 `Orbit-1.0.0-arm64.dmg`（可搭配 `SHA256SUMS.txt` 校验）。
2. 将 **Orbit.app** 拖入 `/Applications`。
3. 由于 `v1.0.0` 目前使用本地 ad-hoc 签名（尚未经过付费 Apple 开发者公证），首次运行前在终端执行一次解除隔离命令即可正常打开：

```bash
xattr -cr /Applications/Orbit.app
open -a Orbit
```

4. 打开 **设置（`⌘,`）→ 安装 CLI**，即可一键将内置 `orbit` 命令软链到 `~/.local/bin/orbit`。

### 方式二：源码编译

环境要求：macOS 14.0+（Apple Silicon）及 Xcode 16+（或 Swift 6.0+ 命令行工具）：

```bash
git clone https://github.com/CxyHFY/orbit.git
cd orbit
./scripts/test.sh
./scripts/build-app.sh
./scripts/install.sh
open -a Orbit
```

> 确保 `~/.local/bin` 已加入 `PATH`，即可在任意终端目录直接调用 `orbit`。

## 快捷键一览

| 快捷键 | 功能 |
|---|---|
| `⌥ Space` | 唤出 / 收起 Orbit 浮窗（可在设置中调整） |
| `⌥⇧ Space` | 静默收集当前剪贴板到浮流 |
| `⌘K` | 命令面板（搜任务、切语言、开关灵动刘海） |
| `⌘1` – `⌘4` | 切换 焦点 / 浮流 / 草稿 / 轨迹 |
| `⌘⇧P` | 显示 / 隐藏悬浮多功能胶囊 |
| `⌘,` | 打开设置 |
| `⌘N` | 聚焦顶部输入框 |
| `Esc` | 关闭当前弹层或收起浮窗 |

## 输入框速记语法

- **任务（默认）**：`修复 OAuth 刷新竞态 !1 @现在 #auth`
- **优先级**：`!1` / `!!` / `!!!`（紧急，兼容全角 `！`）、`!2`（中）、`!3`（低）；普通句末单个 `!` / `！` 会完整保留。
- **时间与队列**：
  - `@现在` / `@专注` / `@now` / `@focus` — 放入今日并立即开始专注
  - `@今天` / `@today` — 放入今日并标记今天截止
  - `@明天` / `@tmr` / `@tomorrow` — 放入今日并标记明天截止
  - `@后天` — 放入今日并标记后天截止
  - `@稍后` / `@浮流` / `@float` / `@later` — 暂存至稍后队列
- **标签**：`#tag` 或 `＃标签`（支持中文免空格连写，自动跳过 URL 锚点与 6 位十六进制色值）
- **代码片段**：`$ docker compose logs -f api #ops`、`` ``` `` 代码块、`` `cmd` `` 或 `代码：` / `命令：` / `code:`
- **笔记**：`. 记得轮换预发证书 @稍后 #infra` 或 `笔记：` / `note:`

## 终端伴侣（`orbit`）

```bash
orbit add "排查重试退避 !1 @现在 #net"
orbit note "预发 Redis 使用 DB 3"
pbpaste | orbit note
orbit snip "git status -sb"
orbit ls --all
orbit focus <编号或关键词>
orbit done <编号或关键词>
orbit standup | pbcopy
orbit lang              # 查看当前语言
orbit lang en           # 切换语言：zh-Hans | zh-Hant | en | ja | ko
orbit path              # 打印 ~/.orbit 仓库路径
orbit --version         # 查看版本号
```

## 更多文档

- [完整产品使用手册（中文）](docs/USER_GUIDE.zh-CN.md)
- [变更日志 CHANGELOG](CHANGELOG.md)
- [参与贡献 CONTRIBUTING](CONTRIBUTING.md)

## 开源协议

本项目基于 [MIT License](LICENSE) 开源，Copyright (c) 2026 CxyHFY。
