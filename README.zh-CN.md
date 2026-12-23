# Colored Pencils — Omarchy 主题

[English](README.md) · [Español](README.es.md) · **简体中文** · [日本語](README.ja.md)

![Colored Pencils 桌面](screenshots/light/desktop.jpg)

```bash
omarchy theme install https://github.com/Freecode100Year/omarchy-Colored-Pencils-Theme
```

彩铅手绘风格的 [Omarchy](https://omarchy.org) 浅色主题。所有颜色都取自第一张壁纸《赛博朋克离子反重力无人机》彩铅草图：粉米色画纸、深玫粉墨线，加上画里的天青、群青、蓝紫和夕阳色。

仓库里有这些：

| 部分 | 是什么 | 位置 |
|---|---|---|
| **Colored Pencils** | 主题本体：配色、八张壁纸（带开场动画）、外壳样式 | `colors.toml`、`backgrounds/`、`shell.*.toml` |
| **Colored Pencils Night** | 夜色版：同样的画，画在深靛蓝纸上 | `variants/colored-pencils-night/` |
| **屏保** | 无人机插画屏保，带时钟、天气和音乐控制 | `screensaver/` |
| **关机动画** | 关机或重启时，壁纸被方形离子漩涡吸进 Omarchy 徽标 | `shutdown/` |
| **音效** | 与开场动画同步的开机音效，以及关机音效 | `sounds/` |
| **扩展配色** | fzf、lazygit、tmux、bat 的配套颜色 | `extras/` |

## 截图

| | Colored Pencils | Colored Pencils Night |
|---|---|---|
| 桌面 | ![桌面](screenshots/light/desktop.jpg) | ![桌面（夜色）](screenshots/night/desktop.jpg) |
| 菜单 | ![菜单](screenshots/light/menu.jpg) | ![菜单（夜色）](screenshots/night/menu.jpg) |
| 应用启动器 | ![应用启动器](screenshots/light/launcher.jpg) | ![应用启动器（夜色）](screenshots/night/launcher.jpg) |
| 通知 | ![通知](screenshots/light/notifications.jpg) | ![通知（夜色）](screenshots/night/notifications.jpg) |
| 锁屏 | ![锁屏](screenshots/light/lock.jpg) | ![锁屏（夜色）](screenshots/night/lock.jpg) |
| 终端与扩展配色 | ![终端](screenshots/light/terminal.jpg) | ![终端（夜色）](screenshots/night/terminal.jpg) |
| 屏保 | ![屏保](screenshots/light/screensaver.jpg) | 两版共用同一张插画 |

## 设计

- **高对比度**：正文 9:1，光标 13:1，其余所有文字色不低于 7:1（WCAG AAA）。不只在纸色上，凡是垫在字下面的底色都达标：光标行、代码块和状态栏、粉色选区。1.5 米外也看得清。
- **七种语法色分明**：关键字、函数、类型、字符串、属性、数字、错误各用一种色相，彼此色差 ΔE 不低于 24。
- **终端 16 色各不相同**：每个亮色取画里相邻的那支彩铅（霓虹玫瑰、橄榄金、叶绿、青绿、靛蓝、紫红），粗体和亮色文字一眼能分开。
- **没有黑色**：本该是黑墨的地方都用画里的深玫红。
- **霓虹边框**：当前窗口边框是壁纸霓虹灯管的洋红 → 天青渐变，弹窗、通知、提示框和锁屏同步。
- **彩铅涂色的菜单**：Omarchy 菜单和应用启动器的选中行像用粉色彩铅轻涂一层，字用推进环天青，背后的桌面蒙一层淡粉；输入管理员密码的弹窗（polkit）也用同样的淡粉蒙层和霓虹边框（`shell.*.toml`）。
- **同一套黑体**：中英文都用 Noto Sans CJK SC。只有屏保为了配合插画，用 Kalam 手写体写英文。

![主题预览](preview.png)

| 用途 | 浅色 | 夜色 | 壁纸里的来源 |
|---|---|---|---|
| 背景 | `#f3e2d8` | `#211a3c` | 画稿纸 / 靛蓝纸 |
| 正文 | `#670151` | `#f9cce9` | 霓虹粉 |
| 关键字 | `#6401b0` | `#d6a3f8` | 霓虹蓝紫 |
| 函数 | `#013aa8` | `#95b7f9` | 城市群青 |
| 属性 | `#024a65` | `#25c7e7` | 推进环天青 |
| 字符串 | `#004f32` | `#2cce98` | 离子光薄荷青 |
| 类型 | `#574103` | `#e7ad25` | 夕阳金 |
| 数字 | `#782d00` | `#f4a37a` | 夕阳橙 |
| 错误 | `#8e021c` | `#f79eaa` | 霓虹玫红 |
| 选中 | `#fed0eb` | `#3e1d4a` | 粉色轻涂 |

## 覆盖范围

切换主题时，Omarchy 会把 `colors.toml` 转成各个程序的配色；它不管的程序由扩展配色补上。

| 程序 | 由谁着色 | 怎么恢复 |
|---|---|---|
| Hyprland 边框、状态栏、菜单、应用启动器、通知、音量亮度提示、锁屏、密码弹窗、提示框 | Omarchy + 本主题的 `shell.*.toml` | 换主题 |
| 终端：foot、Alacritty、Kitty、Ghostty | Omarchy | 换主题 |
| 编辑器：Neovim、Helix、VS Code（及 Cursor、VSCodium）、Obsidian | Omarchy | 换主题 |
| 浏览器：Chrome、Chromium、Brave（工具栏颜色） | Omarchy | 换主题 |
| GTK 和 Qt 程序、btop、fcitx5、键盘背光 | Omarchy | 换主题 |
| Starship 提示符、`ls` 颜色 | 自动跟随终端颜色 | — |
| fzf、lazygit、tmux 状态栏、bat | `extras/install.sh` | `extras/uninstall.sh` |

## Colored Pencils Night 夜色版

夜色版不是简单反色：粉、天青、蓝紫三支彩铅仍是点缀色。八张壁纸重新处理成深靛蓝纸上的霓虹彩铅（只翻转明度，每支彩铅的色相不变），配色在深色纸上按同样的对比度目标重新求解。

```bash
~/.config/omarchy/themes/colored-pencils-theme/variants/install-night.sh            # 安装并切换过去
~/.config/omarchy/themes/colored-pencils-theme/variants/install-night.sh --no-apply # 只安装
```

它在主题选择器里叫 **Colored Pencils Night**，和 Colored Pencils 并列。`variants/uninstall-night.sh` 删除它（正在使用时先切回 Colored Pencils）。

## 开场动画

![开场动画，浅色与夜色](screenshots/intro.jpg)

登录时，以及切换到本主题或换壁纸时，壁纸会从 Omarchy 的方形徽标里画出来：霓虹像素块飞入，在空白画纸正中拼成徽标；徽标点亮，放出一圈圈徽标形状的方形冲击波，轮廓线跟着波前勾出，彩铅排线铺上颜色，最后一道方形的光向外扫过，定格成壁纸。两个版本的每张壁纸都有自己的动画，5.6 秒、60 帧，放在 `backgrounds/intros/`。

动画随主题自带，不用另外安装。`omarchy theme bg intro disable` 可以关掉所有主题的开场动画。`tools/render-intros.py` 负责从壁纸渲染它们。

## 关机动画

![关机动画，浅色与夜色](screenshots/shutdown.jpg)

它不是开场动画的倒放，而是另一套效果：关机或重启时，方形离子漩涡围着 Omarchy 徽标转起来，整张画被撕下，碎成和徽标一样的像素块，被徽标吞掉；一道闪光、两圈徽标形状的霓虹冲击波过后，只剩徽标。两段动画里的徽标，位置和大小都与 Omarchy 自己的关机画面完全重合。全程三秒，电脑会等最后一帧播完再断电。

```bash
~/.config/omarchy/themes/colored-pencils-theme/shutdown/install.sh

omarchy-shell colored-pencils-shutdown preview      # 现在就看，不会关机
omarchy plugin disable colored-pencils.shutdown     # 关掉（enable 重新打开）
```

这是一个可选安装的 Omarchy 外壳插件，用当前壁纸实时绘制，每块屏幕都会播放。只在使用 Colored Pencils 或 Colored Pencils Night 时播放；关闭了 Hyprland 动画时不播。装了下面的音效，关机音效会与它同步。`shutdown/uninstall.sh` 可以卸载；`tools/build-shutdown.sh` 负责编译着色器。

## 开机与关机音效

可选安装的一对音效，由 `tools/render-sounds.py` 为本主题合成。开机音效在登录时跟着开场动画走：霓虹像素块飞入的风声、勾线时的拨弦、铅笔的沙沙声，扫光时响起钟声。关机音效跟着关机动画走：越转越急的吸入声、塌缩的一击，最后一个和弦慢慢消失；没装关机动画也能用，只在关机或重启时播放，注销时不播。

```bash
~/.config/omarchy/themes/colored-pencils-theme/sounds/install.sh

colored-pencils-sounds play startup    # 现在就听
colored-pencils-sounds play shutdown
colored-pencils-sounds volume 40       # 0 到 100，默认 60
colored-pencils-sounds minimum 50      # 输出音量低于此值时，播放期间临时抬高（默认 50，0 为不抬）
colored-pencils-sounds always on       # 用其他主题时也播放
colored-pencils-sounds disable         # 两个都关掉
```

只有正在使用 Colored Pencils 或 Colored Pencils Night 时才会播放；电脑静音时不出声。扬声器和耳机的音量是分开记的；如果当前输出音量太低，播放时会临时抬到下限，播完恢复原样。`sounds/uninstall.sh` 可以卸载。

## 扩展配色：fzf、lazygit、tmux、bat

![终端与扩展配色](screenshots/light/terminal.jpg)

Omarchy 不给这四个程序配色。不装扩展时，lazygit 的选中行是蓝底配正文色（1.3:1），fzf 的当前行是深灰底（1.1:1）；装上后每一行都不低于 7:1。

```bash
~/.config/omarchy/themes/colored-pencils-theme/extras/install.sh             # 已安装的程序全部配上
~/.config/omarchy/themes/colored-pencils-theme/extras/install.sh fzf lazygit # 只配这几个
~/.config/omarchy/themes/colored-pencils-theme/extras/install.sh --list      # 查看可选项
~/.config/omarchy/themes/colored-pencils-theme/extras/uninstall.sh           # 全部撤销
```

- 跟着主题走：Colored Pencils 下用浅色，Colored Pencils Night 下用夜色，换成别的主题就完全不生效（由一个切换主题钩子负责，并会重载正在运行的 tmux）。
- 改动的地方：`~/.bashrc` 和 tmux.conf 里各一段带标记的配置，`~/.config/uwsm/env.d/` 里一个文件，`~/.config/omarchy/hooks/theme-set.d/` 里一个钩子，两个 bat 主题。改动前每个文件都先备份成 `.bak.<时间>`。
- 新开的终端立刻生效；从菜单启动的程序在下次登录后生效。
- `extras/light/` 和 `extras/night/` 里的文件由 `tools/make-extras.py` 从两份 `colors.toml` 生成。

## 屏幕保护程序

![屏幕保护程序](screensaver/preview.jpg)

配套的屏保：无人机插画，加上实时的时钟、日期、电量、网络、天气和正在播放的音乐卡片。它替换 Omarchy 自带的字符画屏保，沿用原来的空闲时间；播放视频时不会触发；不改动 Omarchy 的锁屏。

```bash
~/.config/omarchy/themes/colored-pencils-theme/screensaver/install.sh
```

安装后还会多一个 `colored-pencils-screensaver` 命令：

```bash
colored-pencils-screensaver status             # 是否在运行、当前设置
colored-pencils-screensaver preview            # 立即预览
colored-pencils-screensaver set clock 24h      # 修改设置，立即生效
colored-pencils-screensaver set weather false  # 完全不访问天气服务
colored-pencils-screensaver keys               # 全部设置项和默认值
colored-pencils-screensaver disable            # 停用，还给 Omarchy 自带屏保
colored-pencils-screensaver enable             # 重新启用
colored-pencils-screensaver uninstall          # 彻底卸载
```

### 设置

设置保存在 `~/.config/colored-pencils-screensaver/config.json`。每一项都可以不写；运行中改动会立即生效。完整示例：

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

| 设置项 | 默认值 | 含义 |
|---|---|---|
| `timeout` | 沿用 Omarchy 的 | 空闲多少秒后出现 |
| `clock` | `12h` | `12h` 或 `24h` |
| `showDate`、`showBattery`、`showNetwork` | `true` | 显示日期、电量、Wi-Fi 状态 |
| `weather` | `true` | 设为 `false` 时完全不访问 wttr.in，也不显示天气 |
| `weatherLocation` | Omarchy 天气的位置 | 天气所用的城市 |
| `weatherUnits` | `metric` | `metric`（摄氏）或 `imperial`（华氏） |
| `weatherRefreshMinutes` | `30` | 多少分钟更新一次，最少 10 |
| `showMedia` | `true` | 显示正在播放的音乐卡片 |
| `mediaControls` | `true` | 让音乐按钮可以点（见下文） |
| `wakeSeconds` | `6` | 为操作按钮唤醒后，静置多少秒再退出 |

### 音乐控制

上一首 / 播放暂停 / 下一首这三个彩铅按钮控制正在播放的播放器（任何支持 MPRIS 的播放器：Spotify、浏览器标签页、mpv……）。有音乐在播放时，第一次移动鼠标或点击不会关掉屏保，而是显示指针，按钮可以点。之后 `wakeSeconds` 秒没有操作、点在按钮以外的地方、或按任意键，屏保就退出。没有音乐时，任何操作都会立即关闭屏保。把 `mediaControls` 设为 `false`，按钮只作装饰，任何操作都直接关闭屏保。

### 天气

天气来自 wttr.in，城市用 `weatherLocation`，不填则用 Omarchy 天气的位置；只发送城市名。最近一次结果保存在 `~/.cache/colored-pencils-screensaver/weather.json`：断网时屏保显示这份结果（变淡），还没有结果时显示 "Weather offline"。没装 curl 时天气一栏直接不显示，其他功能照常。

## 安装与卸载的保护

每个安装脚本在改动之前先检查依赖，改动的每个文件都先备份，中途任何一步失败都会把一切恢复原样：

- `screensaver/install.sh` 检查 Quickshell（`qs`）、jq 和 systemd 用户会话，以及 `~/.config/omarchy/shell.json` 是否有效。重复运行会更新文件，并保持屏保原来的开关状态（`--enable` 打开它，`--no-start` 只装文件）。
- `screensaver/uninstall.sh` 先列出要删除的全部内容再询问（`-y` 跳过询问），备份 `~/.config/omarchy/shell.json`，并把 Omarchy 的屏保时间还回去。
- `extras/install.sh` 和 `extras/uninstall.sh` 同理；卸载只删除它们加上的标记段和文件。
- `variants/install-night.sh` 一步完成复制；`variants/uninstall-night.sh` 不会让桌面停在一个已被删除的主题上。

## 壁纸

八张 2560×1600 壁纸都由作者用 AI 生成，再按内容感知方式缩放到 16:10 屏幕铺满，画面和文字都不裁切、不压扁。默认使用赛博朋克无人机 `1-ion-drone-sketch.jpg`。用 Super + Ctrl + Space 切换。

| | Colored Pencils | Colored Pencils Night | 推荐场景 |
|---|---|---|---|
| `1-ion-drone-sketch.jpg` — 彩铅草图 | ![1](screenshots/wallpapers/light-1.jpg) | ![1（夜色）](screenshots/wallpapers/night-1.jpg) | 日常桌面：配色就取自这张，窗口放左边时无人机和城市仍露在外面 |
| `2-ion-drone-blueprint.jpg` — 蓝图卡片 | ![2](screenshots/wallpapers/light-2.jpg) | ![2（夜色）](screenshots/wallpapers/night-2.jpg) | 共享屏幕和演示：线条最粗，缩小后依然清楚 |
| `3-nuclear-submarine-blueprint.jpg` — 核潜艇蓝图 | ![3](screenshots/wallpapers/light-3.jpg) | ![3（夜色）](screenshots/wallpapers/night-3.jpg) | 长时间写作和写代码：最安静，文字背后留白最多 |
| `4-anti-gravity-drone-concept.jpg` — 反重力无人机设定稿 | ![4](screenshots/wallpapers/light-4.jpg) | ![4（夜色）](screenshots/wallpapers/night-4.jpg) | 浮动窗口、干净的桌面：最亮、最空 |
| `5-arleigh-burke-destroyer-blueprint.jpg` — 阿利·伯克级宙斯盾驱逐舰蓝图海报 | ![5](screenshots/wallpapers/light-5.jpg) | ![5（夜色）](screenshots/wallpapers/night-5.jpg) | 窗口平铺在右侧：左边的舰体、参数和侧视图依然可见 |
| `6-f-16v-viper-blueprint.jpg` — F-16V 战隼彩铅技术蓝图 | ![6](screenshots/wallpapers/light-6.jpg) | ![6（夜色）](screenshots/wallpapers/night-6.jpg) | 喜欢细节丰富的桌面：线条最多，满是视图、尺寸标注和挂载 |
| `7-b-52-stratofortress-blueprint.jpg` — B-52 同温层堡垒蓝图海报 | ![7](screenshots/wallpapers/light-7.jpg) | ![7（夜色）](screenshots/wallpapers/night-7.jpg) | 窗口排在屏幕下方：轰炸机占满上半部分，始终露在外面 |
| `8-maya-class-destroyer-blueprint.jpg` — 摩耶级宙斯盾驱逐舰蓝图海报 | ![8](screenshots/wallpapers/light-8.jpg) | ![8（夜色）](screenshots/wallpapers/night-8.jpg) | 喜欢色彩丰富的桌面：舰体周围是夕阳、城市和海浪，下半部分留白较多 |

屏保插画同样由作者用 AI 生成；画里的时钟、日期、状态和音乐文字都已抹掉，改为实时绘制。

## 常见问题

**安装屏保时提示找不到 Quickshell**：Omarchy 自己的外壳就运行在 Quickshell 上，所以 `qs` 通常是有的。用 `command -v qs` 检查；如果没有，运行 `omarchy pkg add quickshell`。安装脚本会在改动任何东西之前停下。

**屏保一直不出现**
- `colored-pencils-screensaver status` 显示服务是否在运行，以及使用的空闲时间。
- Omarchy 的屏保开关（`omarchy toggle screensaver`）和保持唤醒模式（`omarchy toggle idle`）会阻止它，和阻止 Omarchy 自带屏保一样。
- 正在播放视频，或有程序持有空闲抑制，屏保会有意不出现。
- 彻底关闭空闲检测的工具（禁止锁屏的插件、防休眠类程序）也会让它不出现。
- `colored-pencils-screensaver preview` 可以确认它能否正常绘制；`journalctl --user -u colored-pencils-screensaver` 查看报错。

**天气是空的**
- 没有天气一栏：`weather` 设为了 `false`，或者没装 curl。
- 显示 "Weather offline"：没有网络，也还没有缓存；下次刷新时会补上。
- 天气变淡：显示的是缓存里的上一次结果，正在等网络。
- 城市不对：设置 `weatherLocation`。用 `curl "https://wttr.in/Lisbon?format=%t|%C"` 测试天气服务。

**出现方框或字体不对**：主题需要 Noto Sans CJK SC：运行 `fc-list | grep "Noto Sans CJK SC"`，没有输出就 `omarchy pkg add noto-fonts-cjk`。终端字体用 `omarchy font set "Noto Sans Mono CJK SC"` 设置。屏保自带 Kalam 和 Tomorrow 字体（SIL OFL 授权，在 `screensaver/fonts/`）；中文、日文歌名回落到 Noto Sans CJK。

**扩展配色没生效**：新开一个终端（从菜单启动的程序需要重新登录）。`ls -l ~/.local/share/colored-pencils-extras/current` 显示当前用的是哪套：`light`、`night`，或其他主题下的 `none`。

## Starship 提示符

Starship 使用终端颜色名，会自动跟随主题。配套写法：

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

## 检查改动

`tools/check.sh` 检查整个仓库：所有 TOML 和 JSON 都能解析，每种文字色在每种底色上都达到对比度目标，壁纸都是 2560×1600，README 提到的文件都存在，四种语言的 README 提到的文件一致，生成的扩展配色是最新的，脚本通过 `bash -n` 和 ShellCheck。GitHub 在每次推送时都会运行它（`.github/workflows/check.yml`）。
