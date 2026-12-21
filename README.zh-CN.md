# Colored Pencils — Omarchy 主题

[English](README.md) · [Español](README.es.md) · **简体中文** · [日本語](README.ja.md)

![Colored Pencils 桌面壁纸](backgrounds/1-ion-drone-sketch.jpg)

```bash
omarchy theme install https://github.com/Freecode100Year/omarchy-Colored-Pencils-Theme
```

彩铅手绘风格的 [Omarchy](https://omarchy.org) 浅色主题。所有颜色都取自第一张壁纸《赛博朋克离子反重力无人机》彩铅草图：粉米色画纸、深玫粉墨线，加上画里的天青、群青、蓝紫和夕阳色。

## 设计

- **高对比度**：正文 9:1，光标 13:1，其余所有文字色不低于 7:1（WCAG AAA）。不只在纸色上，凡是垫在字下面的底色都达标：光标行、代码块和状态栏、粉色选区。
- **七种语法色分明**：关键字、函数、类型、字符串、属性、数字、错误各用一种色相，彼此色差 ΔE 不低于 24。
- **终端 16 色各不相同**：每个亮色取画里相邻的那支彩铅（霓虹玫瑰、橄榄金、叶绿、青绿、靛蓝、紫红），粗体和亮色文字一眼能分开。
- **霓虹边框**：当前窗口边框是壁纸霓虹灯管的洋红 → 天青渐变，弹窗、通知、提示框和锁屏同步。
- **彩铅涂色的菜单**：Omarchy 菜单和应用启动器的选中行像用粉色彩铅轻涂一层，字用推进环天青，背后的桌面蒙一层淡粉；输入管理员密码的弹窗（polkit）也用同样的淡粉蒙层和霓虹边框（`shell.*.toml`）。

![主题预览](preview.png)

| 用途 | 颜色 | 壁纸里的来源 |
|---|---|---|
| 背景 | `#f3e2d8` | 画稿纸 |
| 正文 | `#670151` | 霓虹粉压深 |
| 关键字 | `#6401b0` | 霓虹蓝紫 |
| 函数 | `#013aa8` | 城市群青 |
| 属性 | `#024a65` | 推进环天青 |
| 字符串 | `#004f32` | 离子光薄荷青 |
| 类型 | `#574103` | 夕阳金 |
| 数字 | `#782d00` | 夕阳橙 |
| 错误 | `#8e021c` | 霓虹玫红 |
| 选中 | `#fed0eb` | 粉色轻涂 |

## 屏幕保护程序

![屏幕保护程序](screensaver/preview.jpg)

配套的屏保：无人机锁屏插画，加上实时的时钟、日期、电量、网络、天气和正在播放的音乐卡片。它替换 Omarchy 自带的字符画屏保，沿用原来的空闲时间；播放视频时不会触发；不改动 Omarchy 的锁屏。

```bash
~/.config/omarchy/themes/colored-pencils-theme/screensaver/install.sh
```

- 预览（任意输入即关闭）：`CP_SCREENSAVER_PREVIEW=1 qs -p ~/.local/share/colored-pencils-screensaver/shell.qml`
- 卸载：`~/.config/omarchy/themes/colored-pencils-theme/screensaver/uninstall.sh`
- 画法和插画一致：彩铅风格的时钟数字（`screensaver/tools/render-clock.py`）、插画原有的铅笔图标、Kalam 手写体。中文、日文歌名用系统黑体显示。Kalam 和 Tomorrow 是 SIL OFL 字体，随附在 `screensaver/fonts/`。

## 推荐搭配

**字体**：中文和英文统一用思源黑体等宽版。

```bash
omarchy font set "Noto Sans Mono CJK SC"
```

**Starship 提示符**：使用终端色名，自动跟随主题。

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

## 壁纸

四张 2560×1600 壁纸都由作者用 AI 生成，并用内容感知缩放铺满 16:10 屏幕，画面没有裁切。

1. `1-ion-drone-sketch.jpg`：彩铅草图
2. `2-ion-drone-blueprint.jpg`：设计图卡片
3. `3-nuclear-submarine-blueprint.jpg`：彩铅深海核潜艇技术蓝图
4. `4-anti-gravity-drone-concept.jpg`：彩铅反重力无人机概念图

屏保插画同样由作者用 AI 生成，画里原有的时钟、日期、状态和音乐文字已擦除，改为实时绘制。
