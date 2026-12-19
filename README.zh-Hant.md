<div align="center">

<img src="Assets/logo.png" width="128" alt="Chiikawa Snowflake Logo">

# Chiikawa Snowflake ❄️🎄

**超輕量 Pure Swift macOS Menu Bar 桌面雪景小工具：飄雪物理、全部 11 位互動 Chiikawa 桌寵（企喺 Dock 上面），以及 3D Minecraft & Chiikawa 薑餅人聖誕樹。**

[English](README.md) · [繁體中文](README.zh-Hant.md) · [日本語](README.ja.md)

</div>

---

## 功能特色

- **透明點擊穿透懸浮視窗**
  - 以 `NSWindow.Level.floating` 與 `ignoresMouseEvents = true` 懸浮喺桌面最上層，唔影響日常點擊。
  - 支援多螢幕、所有 Spaces 與全螢幕輔助顯示，而且唔會佔用 Dock 圖示（`LSUIElement = true`）。
- **輕量雪花物理引擎**
  - 遠近景層次飄雪（細雪慢飄，近景為旋轉六角晶體雪花）。
  - **滑鼠吹雪互動**：透過 `NSEvent.mouseLocation` 計算滑鼠速度吹散雪花（**無需輔助使用權限**）。
  - 可自由調較雪量（`20–320`）、風向與風力，並可開關螢幕底部薄積雪（預設關閉）及一鍵清除。
- **全部 11 位互動 Chiikawa 桌面寵物（企喺 Dock 上方）**
  - 收錄 **吉伊卡哇、小八、烏薩奇、小桃、獅薩、海獺、栗子饅頭、古本屋、那個孩子、大強、海妖**，精準貼齊 Dock 欄頂邊散步。
  - 可喺 Menu Bar 自由揀選邊幾位出場（`預設三人` = **吉伊卡哇、小八、烏薩奇**、`全選` 或逐隻勾選），採用**按需懶加載（Lazy Load）**，未勾選唔會佔用記憶體。
  - 自主行為狀態機：`idle`（待機）、`walk`（左右彈跳跑）、`work`（打工）、`wave`（揮手）、`jump`（開心跳）、`review`（周圍望）。
  - **雙造型並存一鍵切換**：**經典版** / **聖誕帽版**（聖誕帽為動態獨立繪製，跟住跳躍、跑動同揮手自然擺動，零格仔重疊！）。
  - **滑鼠互動 / 摸摸頭**：
    - 滑鼠靠近時會使用 **16 方向 `look` 動畫** 望住你個游標。
    - 喺角色頭仔或身上輕輕左右郁動即可摸摸頭，角色會開心跳起 / 揮手並飄出粉紅心心 `♥` 與金色閃光 `✦`！
- **兩款可愛聖誕樹（企喺 Dock 上方）**
  - **`3D MC樹`**：等角方塊風 3D Minecraft 聖誕樹（積雪杉木方塊、發光金星、紅藍綠立方體禮物盒）。
  - **`Chiikawa`**：薑餅人三人組插畫聖誕樹（小八、吉伊卡哇、烏薩奇）。
  - 可隨時切換 **`3D MC樹`** / **`Chiikawa`** / **`關閉`**。
- **專屬聖誕帽 Hachiware App 圖示**
  - 內建多解析度 macOS 圓角 `AppIcon.icns`（`16×16` 至 `512×512@2x`）。
- **Menu Bar 控制面板與多語言（i18n）**
  - 支援 **繁體中文 / 日本語 / English** 即時切換（預設跟據系統語言自動偵測）。
  - 所有設定自動儲存於 `UserDefaults`，關閉所有特效時自動暫停 `TimelineView` 省電。

## 系統需求

- macOS 14.0 (Sonoma) 或以上
- Swift 6 / Xcode Command Line Tools（從源碼編譯用）

## 安裝 / 編譯

### 方法一：使用 DMG（GitHub Releases）

1. 下載 `Snowflake.dmg`，打開後將 **Snowflake.app** 拖入 **Applications**。
2. 由於本工具為 Ad-hoc 簽名之開源小工具，第一次開啟可能會被 macOS Gatekeeper 攔截，可選擇：
   - 喺 Terminal 執行 `xattr -cr /Applications/Snowflake.app`，**或**
   - 前往 **系統設定 → 隱私權與安全性** 點擊 **「仍要打開」**。

### 方法二：從源碼編譯（推薦）

```zsh
chmod +x build_app.sh build_dmg.sh
./build_app.sh
open Snowflake.app
```

如果想自行打包 `.dmg`：

```zsh
./build_dmg.sh
```

啟動後點擊右上角 Menu Bar 嘅雪花圖示（`❄️`）即可打開控制面板。

## 專案結構

```text
.
├── Package.swift
├── build_app.sh                 # 編譯與簽名 Snowflake.app (com.block81838.snowflake)
├── build_dmg.sh                 # 打包成可拖拉安裝的 Snowflake.dmg
├── Assets/
│   ├── AppIcon.icns             # 多解析度 macOS App 圖示
│   ├── logo.png                 # 圓角 Logo 預覽圖
│   ├── pets/                    # 11 位 Chiikawa 角色 sprite sheets + santa_hat.png
│   └── tree/
│       ├── minecraft_tree.png   # 3D Minecraft 方塊聖誕樹
│       └── chiikawa_tree.png    # Chiikawa 薑餅人三人組聖誕樹
└── Sources/Snowflake/
    ├── main.swift
    ├── AppDelegate.swift
    ├── AppSettings.swift
    ├── Localization.swift       # 繁中 / 日本語 / EN
    ├── MenuBarPopoverView.swift
    ├── OverlayWindowController.swift
    ├── SnowOverlayView.swift
    ├── SnowSimulation.swift
    ├── DesktopPetSimulation.swift
    └── ChiikawaPetRenderer.swift
```

## 致謝與聲明

- 桌寵 sprite sheets（`chiikawa`、`hachiware`、`usagi`、`momonga`、`shisa`、`rakko`、`kurimanju`、`furuhonya`、`anoko`、`dekatsuyo`、`siren`）來源：**[heelee912/chiikawa-dots-pets](https://github.com/heelee912/chiikawa-dots-pets)**。
- Chiikawa 及所有相關角色版權歸 **Nagano** 及相關權利人所有；本專案為非官方、非商業之個人桌面欣賞作品。

## 授權條款（License）

本專案源碼採用 **[WTFPL](LICENSE)** 授權；第三方 sprite sheets 及 Chiikawa 相關角色版權仍歸各自權利人所有。

## Co-Author

- 本專案由 **Antigravity**（Google DeepMind）共同協作完成。
