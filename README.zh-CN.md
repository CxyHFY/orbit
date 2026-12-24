<h1 align="center">Orbit（浮标）</h1>

<p align="center">
  <strong>按 ⌥ Space，在编辑器或终端里记任务、存命令、开始专注。</strong>
</p>

<p align="center">
  <a href="https://github.com/CxyHFY/orbit/releases/tag/v1.0.0"><img src="https://img.shields.io/badge/release-v1.0.0-0A84FF?style=flat-square" alt="Release v1.0.0" /></a>
  <img src="https://img.shields.io/badge/macOS-14.0%2B%20%7C%20Apple%20Silicon-111827?style=flat-square&logo=apple&logoColor=white" alt="macOS 14+ Apple Silicon" />
  <img src="https://img.shields.io/badge/Swift-6.0-F05138?style=flat-square&logo=swift&logoColor=white" alt="Swift 6.0" />
  <img src="https://img.shields.io/badge/依赖数-0-10B981?style=flat-square" alt="零外部依赖" />
  <a href="LICENSE"><img src="https://img.shields.io/badge/license-MIT-6366F1?style=flat-square" alt="MIT License" /></a>
</p>

<p align="center">
  <a href="https://github.com/CxyHFY/orbit/releases/tag/v1.0.0"><strong>下载 Mac 版</strong></a> · <a href="#安装方式apple-silicon">安装说明</a> · <a href="docs/USER_GUIDE.zh-CN.md">使用手册</a> · <a href="README.md">English</a>
</p>

![输入“修复搜索超时 !1 @现在 #api”，Orbit 预览优先级和标签，回车后开始 25 分钟倒计时](assets/readme/zh-CN/capture.gif)

Orbit 常驻 macOS 菜单栏，任务和笔记会自动保存为本地 Markdown 文件。

比如在 Xcode 里发现搜索超时，按 `⌥ Space` 唤出浮窗，输入 `修复搜索超时 !1 @现在 #api` 再回车。Orbit 会把任务标为 **P1**，加上 `#api` 标签，并启动默认的 **25 分钟**倒计时。

## 收起主窗，继续专注

把指针移到屏幕顶部的**灵动刘海**，就能查看今日任务、暂停计时，或输入 `. 弱网下也会复现 #api` 存一条笔记。把链接、文本或文件拖到刘海上，就能在浮流里找到它们。对于文件，Orbit 只记录本地路径。

在浮窗里按 `⌘⇧P` 打开**悬浮胶囊**，把它拖到顺手的位置。收起主窗后，仍能看到当前任务和剩余时间。

<p align="center">
  <img src="assets/readme/zh-CN/notch.gif" width="720" alt="在灵动刘海输入一条弱网排查笔记，保存后刘海收起，悬浮胶囊继续显示任务和倒计时" />
</p>

## 从排查问题到写日报

<table>
  <tr>
    <td width="50%" valign="top">
      <p><strong>焦点</strong> · <kbd>⌘1</kbd></p>
      <p><a href="assets/readme/zh-CN/focus.webp"><img src="assets/readme/zh-CN/focus.webp" alt="曜石深色的焦点页，搜索超时任务正在计时，输入框预览明天到期的 P2 任务" width="100%" /></a></p>
      <p>专注计时不中断，也能安排明天的任务。</p>
    </td>
    <td width="50%" valign="top">
      <p><strong>浮流</strong> · <kbd>⌘2</kbd></p>
      <p><a href="assets/readme/zh-CN/stream.webp"><img src="assets/readme/zh-CN/stream.webp" alt="浮流里的 Swift 测试命令、Figma 笔记和 Safari 接口文档笔记" width="100%" /></a></p>
      <p>按应用、仓库或标签找回命令，一键复制。</p>
    </td>
  </tr>
  <tr>
    <td width="50%" valign="top">
      <p><strong>草稿</strong> · <kbd>⌘3</kbd></p>
      <p><a href="assets/readme/zh-CN/scratch.webp"><img src="assets/readme/zh-CN/scratch.webp" alt="多标签草稿板里的搜索超时复现步骤和下一步清单" width="100%" /></a></p>
      <p>用 Markdown 写下复现步骤，选中一行就能转为任务。</p>
    </td>
    <td width="50%" valign="top">
      <p><strong>轨迹</strong> · <kbd>⌘4</kbd></p>
      <p><a href="assets/readme/zh-CN/log.webp"><img src="assets/readme/zh-CN/log.webp" alt="轨迹按天列出完成项，今天已完成 3 项、专注 1 小时 6 分钟" width="100%" /></a></p>
      <p>回顾完成项和专注时长，一键复制 Markdown 日报。</p>
    </td>
  </tr>
</table>

## 核心亮点

- **全屏时也能速记**，无需切换桌面。输入框支持中英文指令和全角符号，连写 `排查超时！2＠明天＃后端` 也可以。
- **自动记录来源**，方便回到当时的工作环境。浮窗能记录前台应用和可读取的窗口标题，在 Git 项目里用 `orbit` 命令添加任务则会附上 `仓库名@分支名`。
- **原生玻璃效果**随系统版本调整。macOS 26 及以上使用 Liquid Glass，macOS 14–15 使用系统视觉效果。外观可跟随系统，也可选釉白玻璃或深空曜石，还能切换标准和通透两种玻璃样式。
- **五种语言随时切换**，无需重启。默认使用简体中文，也支持繁体中文、英语、日语和韩语。

## 数据与隐私

Orbit 使用 Swift 6、SwiftUI 和 AppKit 构建，没有第三方依赖。无需注册账号，不收集遥测数据，全局快捷键无需辅助功能或屏幕录制权限。

桌面端与 CLI 共用本机的 `~/.orbit/orbit.json`，在终端添加的任务会同步出现在浮窗里。Orbit 自动生成任务清单 `tasks.md`、草稿 `scratch/*.md` 和日报 `daily/YYYY-MM-DD.md`。可通过 `ORBIT_VAULT_DIR` 指定其他目录。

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
