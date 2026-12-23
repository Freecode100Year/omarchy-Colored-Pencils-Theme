# Colored Pencils — Omarchy テーマ

[English](README.md) · [Español](README.es.md) · [简体中文](README.zh-CN.md) · **日本語**

![Colored Pencils のデスクトップ](screenshots/light/desktop.jpg)

```bash
omarchy theme install https://github.com/Freecode100Year/omarchy-Colored-Pencils-Theme
```

色鉛筆の手描き風ライトテーマです（[Omarchy](https://omarchy.org) 用）。すべての色は 1 枚目の壁紙、温かみのある紙に描かれたサイバーパンクのイオン反重力ドローンの色鉛筆スケッチから採っています。ピンククリームの紙、深いネオンピンクの線、そして絵の中のシアン、ウルトラマリン、バイオレット、夕焼けの色です。

このリポジトリの中身:

| 部分 | 内容 | 場所 |
|---|---|---|
| **Colored Pencils** | テーマ本体：配色、壁紙 8 枚（イントロ動画つき）、シェルのスタイル | `colors.toml`、`backgrounds/`、`shell.*.toml` |
| **Colored Pencils Night** | ダーク版：同じ絵を深い藍色の紙に | `variants/colored-pencils-night/` |
| **スクリーンセーバー** | 時計・天気・音楽操作つきのドローンのイラスト | `screensaver/` |
| **シャットダウンアニメーション** | シャットダウンや再起動のとき、壁紙が四角いイオンの渦で Omarchy のロゴに吸い込まれる | `shutdown/` |
| **サウンド** | イントロに合わせた起動音と、シャットダウン音 | `sounds/` |
| **エクストラ** | fzf、lazygit、tmux、bat 用のおそろいの配色 | `extras/` |

## スクリーンショット

| | Colored Pencils | Colored Pencils Night |
|---|---|---|
| デスクトップ | ![デスクトップ](screenshots/light/desktop.jpg) | ![デスクトップ（夜）](screenshots/night/desktop.jpg) |
| メニュー | ![メニュー](screenshots/light/menu.jpg) | ![メニュー（夜）](screenshots/night/menu.jpg) |
| アプリランチャー | ![アプリランチャー](screenshots/light/launcher.jpg) | ![アプリランチャー（夜）](screenshots/night/launcher.jpg) |
| 通知 | ![通知](screenshots/light/notifications.jpg) | ![通知（夜）](screenshots/night/notifications.jpg) |
| ロック画面 | ![ロック画面](screenshots/light/lock.jpg) | ![ロック画面（夜）](screenshots/night/lock.jpg) |
| ターミナルとエクストラ | ![ターミナル](screenshots/light/terminal.jpg) | ![ターミナル（夜）](screenshots/night/terminal.jpg) |
| スクリーンセーバー | ![スクリーンセーバー](screenshots/light/screensaver.jpg) | 両方で同じイラスト |

## デザイン

- **高コントラスト** — 本文 9:1、カーソル 13:1、その他の文字色もすべて 7:1 以上（WCAG AAA）。紙の上だけでなく、文字の下に来るすべての面（カーソル行、コードブロックやステータスバー、ピンクの選択範囲）で満たします。1.5 m 離れても読めます。
- **はっきり分かれる 7 つのシンタックス色** — キーワード、関数、型、文字列、プロパティ、数値、エラーがそれぞれ別の色相で、互いに ΔE 24 以上離れています。
- **ターミナル 16 色がすべて別の色** — 明るい色はどれも絵の中の隣の色鉛筆（ネオンローズ、オリーブゴールド、リーフグリーン、ティール、インディゴ、プラム）なので、太字や明るい文字がはっきり区別できます。
- **黒を使わない** — 黒インクになるはずの所は、絵の深いローズ色です。
- **ネオンの枠線** — アクティブウィンドウの枠は壁紙のネオン管のマゼンタ → シアンのグラデーション。ポップアップ、通知、ツールチップ、ロック画面もそろえています。
- **色鉛筆で塗ったメニュー** — Omarchy のメニューとアプリランチャーは、選択行をピンクの色鉛筆でうっすら塗り、文字はスラスターのシアン、背後のデスクトップにはピンクのベールをかけます。管理者パスワードの入力画面（polkit）も同じピンクのベールとネオン枠です（`shell.*.toml`）。
- **ゴシック体ひとつ** — 欧文も中国語・日本語も Noto Sans CJK SC（ゴシック体）です。スクリーンセーバーだけは絵に合わせて手書き風の Kalam で欧文を書きます。

![テーマのプレビュー](preview.png)

| 役割 | ライト | ナイト | 壁紙の中の由来 |
|---|---|---|---|
| 背景 | `#f3e2d8` | `#211a3c` | スケッチ用紙 / 藍色の紙 |
| 本文 | `#670151` | `#f9cce9` | ネオンピンク |
| キーワード | `#6401b0` | `#d6a3f8` | ネオンバイオレット |
| 関数 | `#013aa8` | `#95b7f9` | 街のウルトラマリン |
| プロパティ | `#024a65` | `#25c7e7` | スラスターのシアン |
| 文字列 | `#004f32` | `#2cce98` | イオン光のミント |
| 型 | `#574103` | `#e7ad25` | 夕焼けのゴールド |
| 数値 | `#782d00` | `#f4a37a` | 夕焼けのオレンジ |
| エラー | `#8e021c` | `#f79eaa` | ネオンローズ |
| 選択 | `#fed0eb` | `#3e1d4a` | ピンクの塗り |

## 配色される範囲

テーマを切り替えると、Omarchy が `colors.toml` から各アプリの配色を作ります。Omarchy が手を付けないプログラムはエクストラが補います。

| プログラム | 方法 | 元に戻す |
|---|---|---|
| Hyprland の枠線、バー、メニュー、アプリランチャー、通知、OSD、ロック画面、polkit の入力画面、ツールチップ | Omarchy + このテーマの `shell.*.toml` | テーマを切り替える |
| ターミナル：foot、Alacritty、Kitty、Ghostty | Omarchy | テーマを切り替える |
| エディタ：Neovim、Helix、VS Code（Cursor、VSCodium も）、Obsidian | Omarchy | テーマを切り替える |
| ブラウザ：Chrome、Chromium、Brave（ツールバーの色） | Omarchy | テーマを切り替える |
| GTK と Qt のアプリ、btop、fcitx5、キーボードのバックライト | Omarchy | テーマを切り替える |
| Starship のプロンプト、`ls` の色 | ターミナルの色に自動で追従 | — |
| fzf、lazygit、tmux のステータスライン、bat | `extras/install.sh` | `extras/uninstall.sh` |

## Colored Pencils Night

ダーク版は色を反転しただけではありません。ピンク、空色、青紫の色鉛筆をアクセントとして残しています。壁紙 8 枚は深い藍色の紙に描いたネオン色鉛筆として描き直し（明度だけを反転するので、色鉛筆の色相はそのまま）、配色も暗い紙の上で同じコントラスト目標を満たすように計算し直しました。

```bash
~/.config/omarchy/themes/colored-pencils-theme/variants/install-night.sh            # インストールして切り替える
~/.config/omarchy/themes/colored-pencils-theme/variants/install-night.sh --no-apply # インストールのみ
```

テーマ選択画面に **Colored Pencils Night** として Colored Pencils の隣に並びます。`variants/uninstall-night.sh` で削除できます（使用中なら先に Colored Pencils に戻します）。

## イントロ動画

![イントロ、ライトと夜](screenshots/intro.jpg)

ログイン時と、このテーマや壁紙を選んだときに、Omarchy の四角いロゴから壁紙がひとりでに描かれます。ネオンのブロックが飛んできて白い紙の中央でロゴを組み立て、ロゴが光ってその形の四角い衝撃波を放ち、それを追って輪郭線が広がり、色鉛筆のハッチングが色を塗り、最後に四角い光が外へ通り過ぎて壁紙が完成します。両方のバージョンのすべての壁紙に専用の動画があり、5.6 秒・60 fps、場所は `backgrounds/intros/` です。

テーマに含まれているので、インストールは不要です。`omarchy theme bg intro disable` で全テーマのイントロをオフにできます。`tools/render-intros.py` が壁紙から生成します。

## シャットダウンアニメーション

![シャットダウンアニメーション、ライトと夜](screenshots/shutdown.jpg)

イントロの逆再生ではなく、独自の演出です。シャットダウンか再起動をすると、Omarchy のロゴのまわりに四角いイオンの渦が開き、絵がはがれ、ロゴと同じブロックに砕けてロゴに飲み込まれます。閃光と、ロゴの形をした 2 つのネオンの衝撃波のあとには、ロゴだけが残ります。どちらのアニメーションでも、ロゴの位置と大きさは Omarchy のシャットダウン画面とぴったり同じです。長さは 3 秒で、最後のフレームを待ってから電源が切れます。

```bash
~/.config/omarchy/themes/colored-pencils-theme/shutdown/install.sh

omarchy-shell colored-pencils-shutdown preview      # 今すぐ見る（電源は切れません）
omarchy plugin disable colored-pencils.shutdown     # オフにする（enable で再びオン）
```

お好みで追加できる Omarchy シェルのプラグインで、現在の壁紙からリアルタイムに描画し、すべてのモニターで再生します。Colored Pencils か Colored Pencils Night を使っているときだけ動き、Hyprland のアニメーションがオフなら再生しません。下のサウンドを入れると、シャットダウン音が同期して鳴ります。`shutdown/uninstall.sh` で削除でき、`tools/build-shutdown.sh` がシェーダーをコンパイルします。

## 起動音とシャットダウン音

お好みで追加できる 2 つの音で、`tools/render-sounds.py` がこのテーマのために合成したものです。起動音はログイン時にイントロと一緒に流れます。ネオンのブロックが飛んでくる風切り音、輪郭線に合わせた撥弦、鉛筆の擦れる音、最後の光に合わせた鐘の音です。シャットダウン音はシャットダウンアニメーションに合わせたもので、速まりながら回る吸い込み音、つぶれる一撃、消えていく和音と続きます。アニメーションがなくても使え、シャットダウンか再起動のときだけ鳴り、ログアウトでは鳴りません。

```bash
~/.config/omarchy/themes/colored-pencils-theme/sounds/install.sh

colored-pencils-sounds play startup    # 今すぐ聴く
colored-pencils-sounds play shutdown
colored-pencils-sounds volume 40       # 0〜100、既定は 60
colored-pencils-sounds minimum 50      # 出力音量がこれより低いとき、再生中だけ上げる（既定は 50、0 で無効）
colored-pencils-sounds always on       # ほかのテーマでも鳴らす
colored-pencils-sounds disable         # 両方オフにする
```

Colored Pencils か Colored Pencils Night を使っているときだけ鳴り、ミュート中は無音のままです。スピーカーとヘッドホンの音量は別々に記憶されるため、出力が小さすぎるときは再生中だけ下限まで上げ、終わると元に戻します。`sounds/uninstall.sh` で削除できます。

## エクストラ：fzf、lazygit、tmux、bat

![ターミナルとエクストラ](screenshots/light/terminal.jpg)

Omarchy はこの 4 つに配色しません。エクストラがないと、lazygit の選択行は本文色に青の背景（1.3:1）、fzf の現在行は濃いグレー（1.1:1）になります。エクストラを入れるとどの行も 7:1 以上です。

```bash
~/.config/omarchy/themes/colored-pencils-theme/extras/install.sh             # インストール済みのものすべて
~/.config/omarchy/themes/colored-pencils-theme/extras/install.sh fzf lazygit # これだけ
~/.config/omarchy/themes/colored-pencils-theme/extras/install.sh --list      # 選べるもの
~/.config/omarchy/themes/colored-pencils-theme/extras/uninstall.sh           # すべて元に戻す
```

- テーマに追従します：Colored Pencils ではライト、Colored Pencils Night ではナイトの配色、それ以外のテーマでは何もしません（テーマ切り替えフックが切り替え、動いている tmux サーバーも読み込み直します）。
- 変更する場所：`~/.bashrc` と tmux.conf に目印付きのブロックを 1 つずつ、`~/.config/uwsm/env.d/` にファイル 1 つ、`~/.config/omarchy/hooks/theme-set.d/` にフック 1 つ、bat のテーマ 2 つ。編集するファイルはどれも先に `.bak.<時刻>` として保存します。
- 新しく開いたターミナルではすぐに、メニューから起動するアプリでは次回ログイン後に反映されます。
- `extras/light/` と `extras/night/` のファイルは、2 つの `colors.toml` から `tools/make-extras.py` が生成します。

## スクリーンセーバー

![スクリーンセーバー](screensaver/preview.jpg)

おそろいのスクリーンセーバー：ドローンのイラストに、リアルタイムの時計、日付、バッテリー、Wi-Fi、天気、再生中の音楽カードを表示します。Omarchy の ASCII スクリーンセーバーを置き換え、アイドル時間はそのまま引き継ぎます。動画の再生中は表示されず、Omarchy のロック画面には触れません。

```bash
~/.config/omarchy/themes/colored-pencils-theme/screensaver/install.sh
```

インストールすると `colored-pencils-screensaver` コマンドも追加されます:

```bash
colored-pencils-screensaver status             # 動いているか、どの設定か
colored-pencils-screensaver preview            # 今すぐ表示する
colored-pencils-screensaver set clock 24h      # 設定を変える（すぐに反映）
colored-pencils-screensaver set weather false  # 天気サービスに一切接続しない
colored-pencils-screensaver keys               # すべての設定と既定値
colored-pencils-screensaver disable            # Omarchy のスクリーンセーバーに戻す
colored-pencils-screensaver enable             # もう一度有効にする
colored-pencils-screensaver uninstall          # 完全に削除する
```

### 設定

設定は `~/.config/colored-pencils-screensaver/config.json` にあります。どの項目も省略でき、動作中に変更しても反映されます。すべての項目を書いた例:

```json
{
  "timeout": 300,
  "clock": "24h",
  "showDate": true,
  "showBattery": true,
  "showNetwork": true,
  "weather": true,
  "weatherLocation": "Lisbon",
  "weatherUnits": "metric",
  "weatherRefreshMinutes": 30,
  "showMedia": true,
  "mediaControls": true,
  "wakeSeconds": 6
}
```

| 項目 | 既定値 | 意味 |
|---|---|---|
| `timeout` | Omarchy の値 | 何秒操作がないと表示するか |
| `clock` | `12h` | `12h` または `24h` |
| `showDate`、`showBattery`、`showNetwork` | `true` | 日付、バッテリー残量、Wi-Fi の状態を表示する |
| `weather` | `true` | `false` なら wttr.in に一切接続せず、天気を表示しない |
| `weatherLocation` | Omarchy の天気の場所 | 天気を表示する都市 |
| `weatherUnits` | `metric` | `metric`（摂氏）または `imperial`（華氏） |
| `weatherRefreshMinutes` | `30` | 何分ごとに更新するか（10 以上） |
| `showMedia` | `true` | 再生中の音楽カードを表示する |
| `mediaControls` | `true` | 音楽ボタンを押せるようにする（下記参照） |
| `wakeSeconds` | `6` | 操作のために起こした後、何秒操作がなければ閉じるか |

### 音楽の操作

前の曲 / 再生・一時停止 / 次の曲の 3 つの色鉛筆ボタンは、再生中のプレーヤー（Spotify、ブラウザのタブ、mpv など MPRIS 対応のもの）を操作します。音楽の再生中は、最初のマウス移動やクリックではスクリーンセーバーが閉じず、ポインターが現れてボタンを押せます。`wakeSeconds` 秒操作がないとき、ボタン以外の場所をクリックしたとき、何かキーを押したときに閉じます。音楽がなければ、どんな操作でもすぐ閉じます。`mediaControls` を `false` にすると、ボタンは飾りになり、どんな操作でも閉じます。

### 天気

天気は wttr.in から、`weatherLocation`（未設定なら Omarchy の天気の場所）の分を取得します。送るのは都市名だけです。最後の結果は `~/.cache/colored-pencils-screensaver/weather.json` に保存され、オフラインのときはそれを薄く表示します。まだ結果がなければ "Weather offline" と表示します。curl がない場合は天気の行を出さないだけで、ほかは普段どおり動きます。

## インストールとアンインストールの安全策

どのインストールスクリプトも、何かを変える前に必要なものを確認し、編集するファイルはすべてバックアップし、途中で失敗したらすべて元に戻します:

- `screensaver/install.sh` は Quickshell（`qs`）、jq、systemd のユーザーセッションがあるか、`~/.config/omarchy/shell.json` が正しいかを確認します。もう一度実行するとファイルを更新し、スクリーンセーバーのオン・オフは元のまま保ちます（`--enable` でオンに、`--no-start` はファイルだけ）。
- `screensaver/uninstall.sh` は削除するものをすべて一覧表示してから確認します（`-y` で確認を省略）。`~/.config/omarchy/shell.json` をバックアップし、Omarchy のスクリーンセーバーの時間を元に戻します。
- `extras/install.sh` と `extras/uninstall.sh` も同じです。アンインストールで消すのは、追加した目印付きのブロックとファイルだけです。
- `variants/install-night.sh` は一度にまとめてコピーし、`variants/uninstall-night.sh` は削除済みのテーマのままデスクトップを残しません。

## 壁紙

2560×1600 の壁紙 8 枚はすべて作者が AI で生成し、内容に応じたリサイズで 16:10 の画面いっぱいに広げています。絵も文字も切り取ったり押しつぶしたりしていません。既定はサイバーパンクのドローン `1-ion-drone-sketch.jpg` です。Super + Ctrl + Space で切り替えます。

| | Colored Pencils | Colored Pencils Night | おすすめの場面 |
|---|---|---|---|
| `1-ion-drone-sketch.jpg` — 色鉛筆スケッチ | ![1](screenshots/wallpapers/light-1.jpg) | ![1（夜）](screenshots/wallpapers/night-1.jpg) | 普段のデスクトップ：配色の元になった 1 枚。ウィンドウを左に置いてもドローンと街が見えます |
| `2-ion-drone-blueprint.jpg` — 設計図カード | ![2](screenshots/wallpapers/light-2.jpg) | ![2（夜）](screenshots/wallpapers/night-2.jpg) | 画面共有やプレゼン：線がいちばん太く、縮小しても見やすい |
| `3-nuclear-submarine-blueprint.jpg` — 原子力潜水艦の設計図 | ![3](screenshots/wallpapers/light-3.jpg) | ![3（夜）](screenshots/wallpapers/night-3.jpg) | 長時間の執筆やコーディング：いちばん落ち着いていて、文字の後ろの余白が多い |
| `4-anti-gravity-drone-concept.jpg` — 反重力ドローンの設定画 | ![4](screenshots/wallpapers/light-4.jpg) | ![4（夜）](screenshots/wallpapers/night-4.jpg) | フローティングウィンドウのすっきりしたデスクトップ：いちばん明るく、余白が多い |
| `5-arleigh-burke-destroyer-blueprint.jpg` — アーレイ・バーク級イージス駆逐艦の設計図ポスター | ![5](screenshots/wallpapers/light-5.jpg) | ![5（夜）](screenshots/wallpapers/night-5.jpg) | ウィンドウを右にタイル配置：左の艦体、諸元、側面図が見えたまま |
| `6-f-16v-viper-blueprint.jpg` — F-16V ファイティング・ファルコンの技術設計図 | ![6](screenshots/wallpapers/light-6.jpg) | ![6（夜）](screenshots/wallpapers/night-6.jpg) | 細部の多いデスクトップが好きな人に：線がいちばん多く、各面図、寸法、搭載兵装でいっぱい |
| `7-b-52-stratofortress-blueprint.jpg` — B-52 ストラトフォートレスの設計図ポスター | ![7](screenshots/wallpapers/light-7.jpg) | ![7（夜）](screenshots/wallpapers/night-7.jpg) | ウィンドウを画面下に並べる配置：上半分いっぱいの爆撃機が見えたまま |
| `8-maya-class-destroyer-blueprint.jpg` — まや型イージス護衛艦の設計図ポスター | ![8](screenshots/wallpapers/light-8.jpg) | ![8（夜）](screenshots/wallpapers/night-8.jpg) | 色鮮やかなデスクトップが好きな人に：艦のまわりに夕日、街、海が広がり、下半分は余白が多め |

スクリーンセーバーのイラストも作者が AI で生成したものです。時計、日付、状態、音楽の文字は消して、リアルタイムに描くようにしています。

## トラブルシューティング

**スクリーンセーバーのインストールで「Quickshell が見つからない」** — Omarchy 自身のシェルが Quickshell で動いているので、通常 `qs` はあります。`command -v qs` で確認し、なければ `omarchy pkg add quickshell`。インストーラーは何も変えないうちに止まります。

**スクリーンセーバーが表示されない**
- `colored-pencils-screensaver status` で、サービスが動いているかと、使っているアイドル時間がわかります。
- Omarchy のスクリーンセーバーのスイッチ（`omarchy toggle screensaver`）とスリープしないモード（`omarchy toggle idle`）は、Omarchy のスクリーンセーバーと同じようにこれも止めます。
- 動画の再生中や、アイドル抑止をかけているプログラムがあるときは、意図して表示しません。
- アイドル自体を無効にするツール（画面ロックを止めるプラグイン、caffeine 系のアプリ）でも表示されません。
- `colored-pencils-screensaver preview` で描画できるか確認でき、`journalctl --user -u colored-pencils-screensaver` でエラーを見られます。

**天気が空**
- 天気の行がない：`weather` が `false`、または curl が入っていません。
- "Weather offline"：ネットワークがなく、キャッシュもまだありません。次の更新で表示されます。
- 天気が薄い：キャッシュの前回の結果で、ネットワークを待っています。
- 都市が違う：`weatherLocation` を設定します。`curl "https://wttr.in/Lisbon?format=%t|%C"` でサービスを試せます。

**文字が四角になる・フォントが違う** — テーマは Noto Sans CJK SC を前提にしています。`fc-list | grep "Noto Sans CJK SC"` で何も出なければ `omarchy pkg add noto-fonts-cjk`。ターミナルのフォントは `omarchy font set "Noto Sans Mono CJK SC"` で設定します。スクリーンセーバーは Kalam と Tomorrow のフォントを同梱しています（SIL OFL、`screensaver/fonts/`）。中国語や日本語の曲名は Noto Sans CJK で表示されます。

**エクストラが反映されない** — 新しいターミナルを開いてください（メニューから起動するアプリは再ログイン後）。`ls -l ~/.local/share/colored-pencils-extras/current` で、使われている配色（`light`、`night`、他のテーマでは `none`）がわかります。

## Starship のプロンプト

Starship はターミナルの色名を使うので、テーマに追従します。おそろいの設定:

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

## 変更のチェック

`tools/check.sh` はリポジトリ全体を確認します：TOML と JSON がすべて読めること、すべての文字色がすべての面でコントラスト目標を満たすこと、壁紙が 2560×1600 であること、README に書かれたファイルが存在すること、4 つの README が同じファイルに触れていること、生成されたエクストラが最新であること、シェルスクリプトが `bash -n` と ShellCheck を通ること。GitHub がプッシュのたびに実行します（`.github/workflows/check.yml`）。
