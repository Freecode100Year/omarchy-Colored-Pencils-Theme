# Colored Pencils — Omarchy テーマ

[English](README.md) · [Español](README.es.md) · [简体中文](README.zh-CN.md) · **日本語**

![Colored Pencils の壁紙](backgrounds/1-ion-drone-sketch.jpg)

```bash
omarchy theme install https://github.com/Freecode100Year/omarchy-Colored-Pencils-Theme
```

色鉛筆の手描き風ライトテーマです（[Omarchy](https://omarchy.org) 用）。すべての色は同梱の壁紙「サイバーパンク・イオン反重力ドローン」の色鉛筆スケッチから抽出しています。ピンクがかったクリーム色の紙、濃いネオンピンクの線、そして絵の中のシアン、ウルトラマリン、バイオレット、夕焼けの色です。

## デザイン

- **高コントラスト** — 本文 9:1、カーソル 13:1、その他すべての文字色も 7:1 以上（WCAG AAA）。
- **見分けやすい 7 色のシンタックスカラー** — キーワード、関数、型、文字列、プロパティ、数値、エラーにそれぞれ別の色相を割り当て、互いに ΔE 23 以上離しています。
- **ネオンの枠線** — アクティブウィンドウの枠線は壁紙のネオン管と同じマゼンタ → シアンのグラデーション。ポップアップ、通知、ロック画面もこれに揃えています。

![テーマのプレビュー](preview.png)

| 用途 | 色 | 壁紙での由来 |
|---|---|---|
| 背景 | `#f3e2d8` | スケッチの紙 |
| 本文 | `#710159` | 濃くしたネオンピンク |
| キーワード | `#6c00be` | ネオンバイオレット |
| 関数 | `#0340b2` | 街のウルトラマリン |
| プロパティ | `#02506c` | スラスターのシアン |
| 文字列 | `#005536` | イオンの光のミント |
| 型 | `#5e4700` | 夕焼けのゴールド |
| 数値 | `#7a3701` | 夕焼けのオレンジ |
| エラー | `#99001f` | ネオンローズ |
| 選択範囲 | `#f7d3ea` | 淡いピンクの塗り |

## スクリーンセーバー

![スクリーンセーバー](screensaver/preview.jpg)

テーマに合わせたスクリーンセーバーです。ドローンのロック画面イラストに、リアルタイムの時計、日付、バッテリー、Wi-Fi、天気、再生中の音楽カードを重ねます。Omarchy 標準の ASCII スクリーンセーバーを置き換えてアイドル時間を引き継ぎ、動画の再生中は起動せず、Omarchy のロック画面には手を加えません。

```bash
~/.config/omarchy/themes/colored-pencils-theme/screensaver/install.sh
```

- プレビュー（何か入力すると閉じます）: `CP_SCREENSAVER_PREVIEW=1 qs -p ~/.local/share/colored-pencils-screensaver/shell.qml`
- アンインストール: `~/.config/omarchy/themes/colored-pencils-theme/screensaver/uninstall.sh`
- 描き方はイラストと同じです。色鉛筆風の時計の数字（`screensaver/tools/render-clock.py`）、イラストにある鉛筆のアイコン、手書き風の Kalam。中国語や日本語の曲名はシステムのゴシック体（黒体）で表示します。Kalam と Tomorrow は SIL OFL のフォントで、`screensaver/fonts/` に同梱しています。

## おすすめの組み合わせ

**フォント** — 欧文も CJK も同じゴシック体（黒体）でそろえます。

```bash
omarchy font set "Noto Sans Mono CJK SC"
```

**Starship プロンプト** — ターミナルの色名を使うので、テーマに自動で追従します。

```toml
[character]
success_symbol = "[❯](bold purple)"
error_symbol = "[✗](bold red)"

[directory]
style = "bold blue"
repo_root_style = "bold purple"

[git_branch]
style = "italic cyan"

[git_status]
style = "yellow"
```

## 壁紙

2 枚の 2560×1600 壁紙は作者が AI で生成し、コンテンツに応じたリサイズで 16:10 画面いっぱいに広げています。絵柄は切り取っていません。

1. `1-ion-drone-sketch.jpg` — 色鉛筆スケッチ
2. `2-ion-drone-blueprint.jpg` — 設計図カード

スクリーンセーバーのイラストも作者が AI で生成したものです。描き込まれていた時計、日付、ステータス、音楽の文字は消し、リアルタイムで描画しています。
