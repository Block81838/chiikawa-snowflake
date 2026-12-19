<div align="center">

<img src="Assets/logo.png" width="128" alt="Chiikawa Snowflake Logo">

# Chiikawa Snowflake ❄️🎄

**Pure Swift製の軽量macOSメニューバーアプリ。雪の物理シミュレーション、Dockの上を歩く全11キャラのちいかわデスクトップペット、そして3Dマイクラ風＆ちいかわクリスマスツリーを楽しめます。**

[English](README.md) · [繁體中文](README.zh-Hant.md) · [日本語](README.ja.md)

</div>

---

## 主な機能

- **透過・クリック透過のフローティングウィンドウ**
  - `NSWindow.Level.floating` と `ignoresMouseEvents = true` により、作業の邪魔をせずにデスクトップ上で表示。
  - マルチディスプレイ、全スペース、フルスクリーン補助に対応し、Dockアイコンは表示されません（`LSUIElement = true`）。
- **軽量な降雪シミュレーション**
  - 奥行きのある雪（遠くは小さな粒、手前は回転する六角形の雪の結晶）。
  - **マウスで雪を吹く**：カーソルを素早く動かすと雪が舞い散ります（アクセシビリティ権限は不要）。
  - 雪の量（`20–320`）、風向き・風力の調整、画面下部の薄い積雪オン/オフ（初期値はオフ）＆クリア機能付き。
- **全11キャラのちいかわデスクトップペット（Dockの上を散策）**
  - **ちいかわ・ハチワレ・うさぎ・モモンガ・シーサー・ラッコ・くりまんじゅう・古本屋・あの子・でかつよ・セイレーン** が Dock の上端に沿って歩きます。
  - メニューバーから登場キャラを自由に選択可能（`初期3人` = **ちいかわ・ハチワレ・うさぎ**、`全員`、または個別オン/オフ）。**遅延読み込み（Lazy Load）** により、表示中のキャラだけメモリを使用します。
  - 自律アニメーション：`idle`（待機）、`walk`（左右にトコトコ歩く）、`work`（作業）、`wave`（手を振る）、`jump`（ジャンプ）、`review`（キョロキョロ）。
  - **2種類の衣装をワンクリック切替**：**通常版** / **サンタ帽版**（サンタ帽は動的に個別描画され、ジャンプや歩行に合わせて揺れ、フレーム間の重なりが起きません）。
  - **視線追尾＆なでなで**：
    - カーソルが近づくと **16方向の `look` アニメーション** で目で追います。
    - 頭や体のあたりでカーソルを優しく動かすと、喜んでジャンプしたり手を振ったりしながらハート `♥` やキラキラ `✦` が浮かびます！
- **2種類のクリスマスツリー（Dockの上）**
  - **`3D MC`**：アイソメトリックな3Dマイクラ風ボクセルツリー（雪の積もったトウヒ、光る金星、プレゼントの箱）。
  - **`ちいかわ`**：ハチワレ・ちいかわ・うさぎのジンジャーブレッド3人組イラストツリー。
  - **`3D MC`** / **`ちいかわ`** / **`オフ`** をいつでも切替可能。
- **カスタム ハチワレ アプリアイコン**
  - サンタ帽ハチワレのマルチ解像度 macOS アイコン `AppIcon.icns`（`16×16` 〜 `512×512@2x`）を収録。
- **メニューバー操作＆多言語対応（i18n）**
  - **English / 繁體中文 / 日本語** をアプリ内から即時切替（初期値はシステム言語を自動判定）。
  - 設定は `UserDefaults` に保存され、全演出オフ時は描画タイムラインを自動停止して省電力動作します。

## 動作環境

- macOS 14.0 (Sonoma) 以降
- Swift 6 / Xcode Command Line Tools（ソースからビルドする場合）

## インストール / ビルド

### 方法1：DMGから（GitHub Releases）

1. `Snowflake.dmg` をダウンロードして開き、**Snowflake.app** を **Applications** へドラッグします。
2. Ad-hoc 署名のため初回起動時に Gatekeeper にブロックされる場合があります。以下のいずれかで起動できます：
   - ターミナルで `xattr -cr /Applications/Snowflake.app` を実行する、**または**
   - **システム設定 → プライバシーとセキュリティ** から **「このまま開く」** をクリックする。

### 方法2：ソースからビルド（おすすめ）

```zsh
chmod +x build_app.sh build_dmg.sh
./build_app.sh
open Snowflake.app
```

配布用 DMG を作成する場合：

```zsh
./build_dmg.sh
```

メニューバー右上の雪の結晶アイコン（`❄️`）をクリックして設定を開けます。

## ディレクトリ構成

```text
.
├── Package.swift
├── build_app.sh                 # Snowflake.app のビルド・署名 (com.block81838.snowflake)
├── build_dmg.sh                 # Snowflake.dmg のパッケージ作成
├── Assets/
│   ├── AppIcon.icns             # マルチ解像度 macOS アプリアイコン
│   ├── logo.png                 # 角丸ロゴプレビュー
│   ├── pets/                    # 全11キャラのスプライトシート + santa_hat.png
│   └── tree/
│       ├── minecraft_tree.png   # 3Dマイクラ風クリスマスツリー
│       └── chiikawa_tree.png    # ちいかわ ジンジャーブレッド3人組ツリー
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

## クレジット・注意事項

- スプライトシート（`chiikawa` / `hachiware` / `usagi` / `momonga` / `shisa` / `rakko` / `kurimanju` / `furuhonya` / `anoko` / `dekatsuyo` / `siren`）は **[heelee912/chiikawa-dots-pets](https://github.com/heelee912/chiikawa-dots-pets)** を利用しています。
- 「ちいかわ」および関連キャラクターの著作権は **ナガノ氏** および各権利者に帰属します。本プロジェクトは個人利用を目的とした非公式・非商用のファンプロジェクトです。

## ライセンス

ソースコードは **[WTFPL](LICENSE)** の下で公開されています。サードパーティ製スプライトシートおよびちいかわ関連キャラクターの著作権は各権利者に帰属します。

## Co-Author

- **Antigravity** (Google DeepMind) が共同制作（Co-Author）として参加しています。
