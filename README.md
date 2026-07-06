<div align="center">

<img src="VisibleTimer/Assets/AppIcon-1024.png" width="120" alt="VisibleTimer icon" />

# 可视化计时器 Visible Timer

**A glanceable menu-bar countdown for macOS — a big red disc that drains as your time runs out. Designed for ADHD.**

**English** · [中文](#中文简介)

[![Build](https://github.com/goubulibz/VisibleTimer/actions/workflows/build.yml/badge.svg)](https://github.com/goubulibz/VisibleTimer/actions/workflows/build.yml)
[![Release](https://img.shields.io/github/v/release/goubulibz/VisibleTimer?sort=semver)](https://github.com/goubulibz/VisibleTimer/releases/latest)
[![License: MIT](https://img.shields.io/badge/License-MIT-black.svg)](LICENSE)
[![Platform](https://img.shields.io/badge/macOS-14%2B-black?logo=apple)](#)

<img src="images/overview.png"  alt="Visible Timer floating panel" />



</div>

> Inspired by the classic **Time Timer**: instead of reading numbers, you *see* the remaining time shrink at a glance.

## Features

- 🍅 **Lives in the menu bar** — a live countdown next to the clock, no Dock clutter.
- 🔴 **Glanceable disc** — a red wedge drains clockwise; tap it to show/hide the digits.
- 🔢 **Digits your way** — keep the countdown numbers always on, or tap-to-peek (they auto-hide while running); shown as `MM:SS`, or `H:MM:SS` once an hour or more remains.
- ⏱️ **Presets + custom** — 5 / 15 / 25 / 45 minutes, or type any duration.
- 🎛️ **Two dial modes** — *整盘* (whole disc = your session) or *时钟* (real 60-minute scale; hours over 60 min stack as red outer rings).
- 🪟 **Floating panel** — always-on-top, **proportionally resizable**, with a **black or white** background.
- 🔔 **Pick your alarm** — choose a built-in macOS system sound, or **any audio file of your own**.
- 🌐 **中文 / English** — toggle the interface language in-app; follows your system language by default.
- 🖥️ **Universal & native** — a tiny SwiftUI app, Apple Silicon + Intel, macOS 14+.

## Install

1. Download the latest **`VisibleTimer-x.y.z.dmg`** from the [**Releases**](https://github.com/goubulibz/VisibleTimer/releases/latest) page.
2. Open the DMG and **drag `Visible Timer` onto the `Applications` folder**.
3. **First launch:** the app is open-source and *not* notarized by Apple, so right-click it in Applications → **Open** → **Open**. You only need to do this once.

   <sub>Prefer the terminal? `xattr -dr com.apple.quarantine /Applications/VisibleTimer.app`</sub>
4. The timer icon appears in your menu bar (top-right). Click it to start.

## Usage

Click the menu-bar icon to open the popover.

- **Set the time** — tap a preset (5 / 15 / 25 / 45), or type any number of minutes and press **Set** / ⏎.
- **Start / pause** — the big red button; **↺** resets to the last duration you set.
- **Peek the digits** — tap the disc to show or hide the remaining time.
- **Two dial modes** — *整盘 / Full* (the disc equals your whole session) or *时钟 / Clock* (a real 60-minute scale; every extra whole hour becomes a red outer ring, e.g. 70 min = 1 ring + a 10-minute disc).

<p align="center">
   <img src="images/panel-en.png" width="300" alt="Visible Timer floating panel" />
</p>

The small icons along the bottom — **hover any of them for a localized tooltip**:

| Icon | What it does |
|:---:|---|
| <img src="images/panel.png" width="22" alt="panel"> | Show / hide the always-on-top **floating panel** (drag a corner to resize proportionally, drag the body to move it) |
| <img src="images/background.png" width="22" alt="background"> | Switch the floating panel background **black / white** |
| <img src="images/digits.png" width="22" alt="digits"> | Countdown digits: **always-on** or **tap-to-peek** |
| <img src="images/language.png" width="22" alt="language"> | Toggle the interface language **中文 / English** |
| <img src="images/sound.png" width="22" alt="sound"> | Pick the **alert sound** — a built-in macOS sound, or **Custom sound…** to choose your own audio file |
| <img src="images/quit.png" width="22" alt="quit"> | Quit |

## Build from source

Requires macOS 14+ and the Xcode **Command Line Tools** (`xcode-select --install`). Full Xcode is *not* required.

```bash
git clone https://github.com/goubulibz/VisibleTimer.git
cd VisibleTimer
./VisibleTimer/build.sh          # → VisibleTimer/VisibleTimer.app (universal)
open VisibleTimer/VisibleTimer.app
```

Optional helper scripts:

```bash
python3 Scripts/make-icon.py     # regenerate the app icon (needs: pip install Pillow)
./Scripts/make-dmg.sh            # package a drag-to-install DMG into dist/
```

## Cutting a release (maintainers)

Releases are fully automated. Just push a version tag:

```bash
git tag v0.2.0
git push origin v0.2.0
```

The [`release`](.github/workflows/release.yml) workflow then builds a universal DMG on a GitHub-hosted Mac and publishes it to a new GitHub Release — no code-signing secrets needed.

## Project layout

```
VisibleTimer/
├── Sources/            # SwiftUI code: model, disc, popover, localization, app entry
├── Assets/AppIcon.icns # app icon, generated by Scripts/make-icon.py
└── build.sh            # swiftc → universal VisibleTimer.app (self-contained Info.plist)
Scripts/
├── make-icon.py        # draw + pack the app icon
├── make-symbol-icons.swift  # render the footer glyphs used in this README
└── make-dmg.sh         # package the DMG
.github/workflows/      # CI build + tagged DMG release
docs/                   # design boards, prototypes, screenshots
images/                 # footer icon PNGs shown in this README
```

## Roadmap

- [ ] Multi-event rings (see `docs/design-board.html` for the concept).

## Contributing

Issues and PRs are welcome. Keep changes small and focused; the whole app is intentionally tiny.

## License

[MIT](LICENSE) © goubulibz

---

### 中文简介

[English](#visible-timer) · **中文**

**Visible Timer** 是一个为 ADHD 患者设计的 macOS 菜单栏可视化计时器开源项目：用一个不断缩小的红色圆盘直观地"看见"剩余时间，灵感来自经典的 Time Timer。为用户提供直观的时间流逝感受。

让我们一起激发自己的无限可能。

- 常驻菜单栏，实时倒计时；红盘顺时针消耗，点按可显隐数字。
- 倒计时数字支持**常显**或**点按临时显示**（运行时自动隐藏）两种模式。
- 预设 5/15/25/45 分钟或自定义；两种表盘模式（整盘 / 60 分钟刻度，超过 60 分钟时每满一小时显示一圈红色外环）。
- 悬浮窗置顶显示，可**等比缩放**，背景可切换**黑 / 白**。
- 提醒铃声可选 **macOS 系统自带声音**，也可**自定义任意音频文件**。
- 界面语言可在应用内切换**中文 / English**，首次启动跟随系统语言。

**安装：** 到 [Releases](https://github.com/goubulibz/VisibleTimer/releases/latest) 下载 `.dmg` → 拖入「应用程序」→ 首次打开时右键 →「打开」（仅需一次）。

**使用：** 

<p align="center">
   <img src="images/panel-cn.png" width="300" alt="Visible Timer floating panel" />
</p>

- 点右上角菜单栏图标展开面板 —— 选预设或输入分钟数后按「设定」；大按钮开始/暂停，↺ 复位。
- 点圆盘可临时显隐数字。底部一排小图标（悬停在图标上有对应功能提示）依次为:

| 图标 | 功能 |
|:---:|---|
| <img src="images/panel.png" width="22" alt="悬浮窗"> | 显隐置顶**悬浮窗**（拖角等比缩放、拖动窗体移动） |
| <img src="images/background.png" width="22" alt="背景"> | 悬浮窗背景**黑 / 白**切换 |
| <img src="images/digits.png" width="22" alt="数字"> | 倒计时数字：**常显** / **点按临时显示** |
| <img src="images/language.png" width="22" alt="语言"> | 界面语言**中文 / English** 切换 |
| <img src="images/sound.png" width="22" alt="铃声"> | 提醒铃声——macOS 系统声音，或「**自定义铃声…**」选自己的音频文件 |
| <img src="images/quit.png" width="22" alt="退出"> | 退出 |

