# Capture Pro

**macOS 轻量录屏工具 · 完全免费 · 开源 · 由 DeepSeek 制作**

当前版本：**v0.0.2**（界面焕新）

**GitHub 仓库**：<https://github.com/TuraCyn-zHan/capture-pro> · **直接下载**：[最新版本 · Capture Pro.dmg](https://github.com/TuraCyn-zHan/capture-pro/releases/latest)

![Capture Pro 界面](docs/screenshot.png)

## 更新内容

### v0.0.2 — 界面焕新

- **全新访达风格界面**：圆角悬浮侧边栏（交通灯收入侧边栏卡片内），侧边栏分为「录制 / 应用（设置 · 关于）/ 位置（录制文件夹）」三组；窗口可自由拖拽调整大小（默认 560×282，最小 520×260）
- **自适应玻璃外观**：macOS 26 及以上使用系统液态玻璃（Liquid Glass），macOS 13–25 使用毛玻璃，跟随系统外观自动切换
- **可自定义窗口背景**：系统玻璃 / 极光 / 日落 / 海洋 / 石墨 / 纯色 / 自定义图片，设置里即时生效并记住
- **新增「关于」页面**：显示版本号与简介；侧边栏底部直达「录制文件夹」
- **页面化布局**：录制、设置、关于改为侧边栏切换的三个页面，设置不再弹独立窗口
- 5 种界面语言的对应文案同步补齐

### v0.0.1 — 首个版本

- 菜单栏常驻录屏工具：原生分辨率 / 1080P、60fps HEVC、系统声音、实时帧率 / 时长 / 体积、暂停 / 取消、开机自启动、5 种语言

## 它能做什么

一个原生、干净、常驻菜单栏的 macOS 屏幕录制工具：

- **原生分辨率 / 1080P** 两种录制分辨率，默认原生分辨率（按屏幕像素 1:1 录制，不缩放不模糊）
- **60 fps** 流畅录制，**HEVC 硬件编码**（体积小、画质好）
- **录制系统声音**（macOS 13+）
- **颜色准确**：采集统一到 sRGB 并写入 BT.709 色彩标签，录出来的画面和真实屏幕一致
- **实时状态**：帧率、已录时长、文件大小实时显示
- **暂停 / 继续 / 取消录制**：暂停不跳帧，取消自动删除半成品文件
- **菜单栏常驻**：关闭主窗口不退出程序，顶部菜单栏的 ◎ 图标一直显示；点图标可重新打开主窗口
- **开机自启动**：开启后登录 macOS 直接在菜单栏显示，不弹出主窗口
- **5 种语言界面**：跟随系统 / 简体中文 / 繁體中文 / 한국어 / 日本語 / English
- **可按版本适配的玻璃外观**：macOS 26 及以上使用液态玻璃控件，macOS 13–25 使用毛玻璃控件
- **访达风格悬浮侧边栏**：macOS 26 访达式的圆角玻璃卡片从窗口边缘悬浮出来，交通灯按钮收纳在卡片内；卡片分组显示录制、应用（设置 / 关于）和位置（录制文件夹，可直接打开最近录屏目录）；窗口默认 560×282，可拖拽调整大小（最小 520×260）
- **可自定义窗口背景**：系统玻璃 / 极光 / 日落 / 海洋 / 石墨 / 纯色 / 自定义图片，在左侧「设置」页选择并记住
- 录完自动在访达中显示文件

## 体积

| 项目 | 大小 |
|---|---|
| App（`Capture Pro.app`） | 约 **890 KB** |
| DMG 安装镜像（`Capture Pro.dmg`） | 约 **1.3 MB** |

零第三方依赖，只需要系统自带的框架。

## 系统要求

- macOS **13.0** 及以上
- **Apple Silicon**（arm64）Mac

## 安装（DMG 拖拽安装）

1. 下载 [`dist/Capture Pro.dmg`](dist/Capture%20Pro.dmg)
2. 双击打开，把 **Capture Pro** 拖到右边的「应用程序」文件夹
3. 推出磁盘映像，在「应用程序」里双击打开

> 本 App 没有做苹果公证（本地 ad-hoc 签名），通过微信/网盘/浏览器传输给别人的时候，对方首次打开若提示「无法验证开发者」：
> **右键点 App → 打开**，或到 系统设置 → 隐私与安全性 → 点「仍要打开」。

### 首次使用

- 第一次录屏时系统会提示授权，到 **系统设置 → 隐私与安全性 → 屏幕录制** 勾上 Capture Pro，然后重新打开 App。
- 想开机自启动：点左侧「设置」勾选「开机时自动启动」，登录后只在顶部菜单栏显示，不弹主窗口。
- App 放在 `/Applications`（应用程序文件夹）里再开启自启动。

## 技术实现

- **Swift + AppKit**，单文件 `main.swift`，无第三方依赖
- **ScreenCaptureKit** 采集屏幕与系统声音（60fps、sRGB）
- **AVAssetWriter + HEVC** 硬件编码，写入 BT.709 色彩标签
- **SMAppService（LaunchAgent）** 实现开机自启动到菜单栏
- **屏录授权稳定**：ad-hoc 签名显式指定 designated requirement 为 bundle identifier，重新构建后屏幕录制授权不失效

## 从源码构建

需要 Xcode Command Line Tools：

```bash
xcode-select --install   # 只需要安装一次
cd CapturePro
./build.sh               # 编译 + 打包 + 签名 → Capture Pro.app
./make_dmg.sh            # 生成拖拽安装版 DMG
```

- 重新生成图标（可选）：`python3 gen_icon.py`（需要 numpy、Pillow）
- DMG 背景图在 `dmg_bg.swift` 里生成（`swift dmg_bg.swift`）
- 构建脚本里的包标识是 `local.turacyn.screenrec`，自启动登录项在 `local.turacyn.screenrec.login.plist`

## 项目结构

```
CapturePro/
├── main.swift                      # 全部源码（约 2200 行）
├── Info.plist                      # App 配置（LSUIElement=1，仅菜单栏）
├── local.turacyn.screenrec.login.plist  # 开机自启动登录项
├── build.sh                        # 编译打包脚本
├── make_dmg.sh                     # 生成 DMG 脚本
├── dmg_bg.swift / dmg_bg*.png      # DMG 窗口背景
├── gen_icon.py                     # App 图标生成脚本
├── AppIcon.icns / AppIcon_1024.png # 图标
├── docs/screenshot.png             # 截图
└── dist/                           # 已构建好的成品
    ├── Capture Pro.app             # App 本体
    └── Capture Pro.dmg             # DMG 安装镜像
```

## 许可证

[MIT](LICENSE) —— 完全免费，随便用、随便改、随便分发。

---

**English**: Capture Pro is a tiny, free and open-source macOS screen recorder made by DeepSeek. It lives in the menu bar, records at 60 fps in HEVC with system audio, supports native / 1080P resolution, 5 UI languages, auto-start at login, a macOS 26 Finder-style floating glass sidebar (traffic lights inside the rounded card) with groupings for recording, app pages and a recordings folder, a resizable window (default 560×282, minimum 520×260), and an adaptive glass UI (Liquid Glass on macOS 26+, frosted glass on older systems) with customizable window backgrounds. Requires macOS 13+ on Apple Silicon. Drag `dist/Capture Pro.dmg`'s app into Applications to install.
