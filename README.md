<div align="center">

<img src="Assets/logo.png" width="128" alt="Chiikawa Snowflake Logo">

# Chiikawa Snowflake ❄️🎄

**A lightweight Pure Swift macOS menu bar app with falling snow, all 11 interactive Chiikawa desktop pets above the Dock, and 3D Minecraft & Chiikawa Christmas trees.**

[English](README.md) · [繁體中文](README.zh-Hant.md) · [日本語](README.ja.md)

</div>

---

## Features

- **Transparent Click-Through Overlay**
  - Floats gently above your desktop (`NSWindow.Level.floating`, `ignoresMouseEvents = true`).
  - Supports multiple displays, all Spaces, and full-screen auxiliary spaces without showing a Dock icon (`LSUIElement = true`).
- **Lightweight Snow Physics**
  - Parallax falling snowflakes (soft distant dots + rotating 6-point foreground crystals).
  - **Mouse wind interaction**: swipe your cursor through the snow to blow it away (no Accessibility permission needed!).
  - Adjustable snow density (`20–320`), wind direction/strength, and optional subtle bottom-edge snow accumulation (off by default) with a clear button.
- **All 11 Chiikawa Desktop Pets (Above the Dock)**
  - Features **Chiikawa, Hachiware, Usagi, Momonga, Shisa, Rakko, Kurimanju, Furuhonya, Anoko, Dekatsuyo, and Siren** walking along the top edge of your macOS Dock.
  - Pick who appears right in the menu bar (`Default 3` = **Chiikawa, Hachiware, Usagi**, `All`, or individual toggles). Sprites are **lazy-loaded** so only enabled characters use memory.
  - Autonomous behaviors: `idle`, `walk`, `work`, `wave`, `jump`, and `review`.
  - **Two coexisting outfits**: switch instantly between **Classic** and **Santa Hat** (dynamically rendered with bouncy hat physics that follows jumps, walks, and waves without clipping).
  - **Mouse interaction & Head-Patting**:
    - Move your cursor nearby and they track it using 16-direction `look` animations.
    - Gently rub your cursor over their head/body to pat them — they celebrate happily while floating hearts `♥` and sparkles `✦` rise above them!
- **Christmas Trees (Above the Dock)**
  - **3D MC**: an isometric voxel Minecraft Christmas tree with snow-capped spruce blocks, cube gift boxes, a pulsing golden star aura, and twinkling lights.
  - **Chiikawa**: an illustrated gingerbread-trio Christmas tree featuring Hachiware, Chiikawa, and Usagi.
  - Switch between **3D MC**, **Chiikawa**, or **Off** anytime.
- **Custom Hachiware App Icon**
  - Multi-resolution macOS squircle `AppIcon.icns` (`16×16` to `512×512@2x`) featuring Santa-hat Hachiware on a wintry snowflake backdrop.
- **Menu Bar Controls & i18n**
  - Instant live switching between **English**, **繁體中文**, and **日本語** (auto-detects system language by default).
  - All preferences persist via `UserDefaults`.
  - Automatically pauses the animation timeline when snow, tree, and pets are all turned off.

## Requirements

- macOS 14.0 (Sonoma) or later
- Swift 6 / Xcode Command Line Tools (to build from source)

## Install / Build

### Option 1: From DMG (GitHub Releases)

1. Download `Snowflake.dmg`, open it, and drag **Snowflake.app** into **Applications**.
2. Because this is an ad-hoc signed open-source app, macOS Gatekeeper may block the first launch. Either:
   - Run `xattr -cr /Applications/Snowflake.app` in Terminal, **or**
   - Go to **System Settings → Privacy & Security** and click **Open Anyway**.

### Option 2: Build from Source (Recommended)

```zsh
chmod +x build_app.sh build_dmg.sh
./build_app.sh
open Snowflake.app
```

To package a distributable DMG yourself:

```zsh
./build_dmg.sh
```

Click the snowflake icon (`❄️`) in your macOS menu bar to open the control panel.

## Project Structure

```text
.
├── Package.swift
├── build_app.sh                 # Builds & signs Snowflake.app (com.block81838.snowflake)
├── build_dmg.sh                 # Packages Snowflake.app into Snowflake.dmg
├── Assets/
│   ├── AppIcon.icns             # Multi-resolution macOS app icon
│   ├── logo.png                 # Rounded logo preview
│   ├── pets/                    # 11 Chiikawa character spritesheets + santa_hat.png
│   └── tree/
│       ├── minecraft_tree.png   # 3D voxel Minecraft Christmas tree
│       └── chiikawa_tree.png    # Chiikawa gingerbread-trio Christmas tree
└── Sources/Snowflake/
    ├── main.swift
    ├── AppDelegate.swift
    ├── AppSettings.swift
    ├── Localization.swift       # EN / 繁中 / 日本語
    ├── MenuBarPopoverView.swift
    ├── OverlayWindowController.swift
    ├── SnowOverlayView.swift
    ├── SnowSimulation.swift
    ├── DesktopPetSimulation.swift
    └── ChiikawaPetRenderer.swift
```

## Credits & Notice

- Desktop pet spritesheets (`chiikawa`, `hachiware`, `usagi`, `momonga`, `shisa`, `rakko`, `kurimanju`, `furuhonya`, `anoko`, `dekatsuyo`, `siren`) are from **[heelee912/chiikawa-dots-pets](https://github.com/heelee912/chiikawa-dots-pets)**.
- Chiikawa and all related characters belong to **Nagano** and their respective rights holders. This is an unofficial, non-commercial fan project for personal desktop enjoyment.

## License

Source code is licensed under the **[WTFPL](LICENSE)** (Do What The Fuck You Want To Public License). Third-party spritesheets and Chiikawa characters remain the property of their respective rights holders.

## Co-Author

- Built with **Antigravity** (Google DeepMind) as co-author.
