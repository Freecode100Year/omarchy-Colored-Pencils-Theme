# Colored Pencils — Omarchy Theme

**English** · [Español](README.es.md) · [简体中文](README.zh-CN.md) · [日本語](README.ja.md)

![Colored Pencils desktop](screenshots/light/desktop.jpg)

```bash
omarchy theme install https://github.com/Freecode100Year/omarchy-Colored-Pencils-Theme
```

A light, hand-drawn colored-pencil theme for [Omarchy](https://omarchy.org). Every color is sampled from the first wallpaper — a colored-pencil sketch of a cyberpunk ion anti-gravity drone on warm paper: pink-cream paper, deep neon-pink ink, and the cyan, ultramarine, violet and sunset tones of the drawing.

What is in this repository:

| Part | What it is | Where |
|---|---|---|
| **Colored Pencils** | The theme: palette, eight wallpapers with intro videos, shell styling | `colors.toml`, `backgrounds/`, `shell.*.toml` |
| **Colored Pencils Night** | Dark variant: the same drawings on deep indigo paper | `variants/colored-pencils-night/` |
| **Screensaver** | Animated drone artwork with clock, weather and music controls | `screensaver/` |
| **Shutdown animation** | The wallpaper is pulled into Omarchy's logo by a square ion vortex when you shut down or restart | `shutdown/` |
| **Sounds** | A startup sound in time with the intro, and a shutdown sound | `sounds/` |
| **Extras** | Matching colors for fzf, lazygit, tmux and bat | `extras/` |

## Screenshots

| | Colored Pencils | Colored Pencils Night |
|---|---|---|
| Desktop | ![Desktop](screenshots/light/desktop.jpg) | ![Desktop, night](screenshots/night/desktop.jpg) |
| Menu | ![Menu](screenshots/light/menu.jpg) | ![Menu, night](screenshots/night/menu.jpg) |
| App launcher | ![App launcher](screenshots/light/launcher.jpg) | ![App launcher, night](screenshots/night/launcher.jpg) |
| Notifications | ![Notifications](screenshots/light/notifications.jpg) | ![Notifications, night](screenshots/night/notifications.jpg) |
| Lock screen | ![Lock screen](screenshots/light/lock.jpg) | ![Lock screen, night](screenshots/night/lock.jpg) |
| Terminal with extras | ![Terminal](screenshots/light/terminal.jpg) | ![Terminal, night](screenshots/night/terminal.jpg) |
| Screensaver | ![Screensaver](screenshots/light/screensaver.jpg) | same artwork in both |

## Design

- **High contrast** — body text 9:1, cursor 13:1, every other text color at least 7:1 (WCAG AAA) — on the paper and on every surface text sits on: the cursor line, code blocks and status bars, and the pink selection. Readable from 1.5 m.
- **Seven distinct syntax colors** — keywords, functions, types, strings, properties, numbers and errors each get their own hue, at least ΔE 24 apart.
- **Sixteen terminal colors, not eight** — each bright color is the neighboring pencil from the drawing (neon rose, olive gold, leaf green, teal, indigo, plum), so bold and bright text stand apart.
- **No black** — what would be black ink is the deep rose of the drawing.
- **Neon borders** — the active window border is the wallpaper's magenta → cyan neon gradient; popups, notifications, tooltips and the lock screen follow it.
- **Pencil-shaded menus** — the Omarchy menu and app launcher mark the chosen row with a pink pencil wash in thruster cyan, and wash the desktop behind them pink; the password prompt (polkit) gets the same pink wash and neon border (`shell.*.toml`).
- **One sans-serif typeface** — Latin and Chinese/Japanese text both use Noto Sans CJK SC (Hei). The screensaver alone writes in Kalam handwriting, to match its artwork.

![Theme preview](preview.png)

| Role | Light | Night | From the wallpaper |
|---|---|---|---|
| Background | `#f3e2d8` | `#211a3c` | sketch paper / indigo paper |
| Text | `#670151` | `#f9cce9` | neon pink |
| Keywords | `#6401b0` | `#d6a3f8` | neon violet |
| Functions | `#013aa8` | `#95b7f9` | city ultramarine |
| Properties | `#024a65` | `#25c7e7` | thruster cyan |
| Strings | `#004f32` | `#2cce98` | ion-glow mint |
| Types | `#574103` | `#e7ad25` | sunset gold |
| Numbers | `#782d00` | `#f4a37a` | sunset orange |
| Errors | `#8e021c` | `#f79eaa` | neon rose |
| Selection | `#fed0eb` | `#3e1d4a` | pink wash |

## What gets themed

Omarchy turns `colors.toml` into every app's colors when you switch themes; the extras cover the programs it leaves alone.

| Program | How | Undo |
|---|---|---|
| Hyprland borders, bar, menu, app launcher, notifications, OSD, lock screen, polkit prompt, tooltips | Omarchy + this theme's `shell.*.toml` | switch theme |
| Terminals: foot, Alacritty, Kitty, Ghostty | Omarchy | switch theme |
| Editors: Neovim, Helix, VS Code (and Cursor, VSCodium), Obsidian | Omarchy | switch theme |
| Browsers: Chrome, Chromium, Brave (toolbar color) | Omarchy | switch theme |
| GTK and Qt apps, btop, fcitx5, keyboard backlight | Omarchy | switch theme |
| Starship prompt, shell `ls` colors | terminal colors, automatically | — |
| fzf, lazygit, tmux status line, bat | `extras/install.sh` | `extras/uninstall.sh` |

## Colored Pencils Night

The dark variant keeps the pencil pink, sky blue and blue-violet as accents instead of inverting the theme: the eight wallpapers are redrawn as neon pencil on deep indigo paper (only the lightness is flipped, so every pencil keeps its hue), and the palette was solved again for the same contrast targets on the dark paper.

```bash
~/.config/omarchy/themes/colored-pencils-theme/variants/install-night.sh            # install and switch to it
~/.config/omarchy/themes/colored-pencils-theme/variants/install-night.sh --no-apply # install only
```

It appears in the theme picker as **Colored Pencils Night**, next to Colored Pencils. `variants/uninstall-night.sh` removes it (switching back to Colored Pencils first if it is in use).

## Intro videos

![The intro, light and night](screenshots/intro.jpg)

At login, and when you pick the theme or one of its wallpapers, the wallpaper draws itself out of Omarchy's square logo: neon blocks fly in and build the logo in the middle of the empty paper, it lights up and sends out square shock waves in its own shape, the outlines sketch themselves behind them, pencil hatching fills in the color, and a last square sheen leaves the finished wallpaper. Every wallpaper has its own, in both variants: 5.6 seconds at 60 fps, in `backgrounds/intros/`.

They come with the theme; there is nothing to install. Switch intros off for every theme with `omarchy theme bg intro disable`. `tools/render-intros.py` renders them from the wallpapers.

## Shutdown animation

![The shutdown animation, light and night](screenshots/shutdown.jpg)

Not the intro in reverse, but an effect of its own: when you shut down or restart, a square ion vortex opens around Omarchy's logo, and the drawing tears loose, breaks into the logo's own blocks and is swallowed by it. A flash, two neon shock waves in the logo's shape, and only the logo is left. Both animations keep it exactly where Omarchy's own shutdown screen shows it, and at the same size. It takes three seconds; the computer waits for the last frame, then powers off.

```bash
~/.config/omarchy/themes/colored-pencils-theme/shutdown/install.sh

omarchy-shell colored-pencils-shutdown preview      # watch it now, without shutting down
omarchy plugin disable colored-pencils.shutdown     # switch it off (enable: back on)
```

It is an optional plugin for the Omarchy shell, drawn live from your current wallpaper on every monitor. It plays only with Colored Pencils or Colored Pencils Night, and not when Hyprland's animations are off. With the sounds below installed, the shutdown sound plays in time with it. `shutdown/uninstall.sh` removes it; `tools/build-shutdown.sh` compiles its shader.

## Startup and shutdown sounds

An optional pair of sounds, synthesized for this theme by `tools/render-sounds.py`. The startup sound follows the intro at login: the rush of the neon blocks, plucked notes for the outlines, pencil scratching, and bells on the closing sheen. The shutdown sound follows the shutdown animation: a rising, spinning pull, the collapse, and one dying chord. It also works without the animation, and plays when you shut down or restart, not when you log out.

```bash
~/.config/omarchy/themes/colored-pencils-theme/sounds/install.sh

colored-pencils-sounds play startup    # hear it now
colored-pencils-sounds play shutdown
colored-pencils-sounds volume 40       # 0 to 100, default 60
colored-pencils-sounds minimum 50      # raise a quieter output to this while they play (default 50, 0: never)
colored-pencils-sounds always on       # also with other themes
colored-pencils-sounds disable         # switch both off
```

They play only while Colored Pencils or Colored Pencils Night is in use, and a muted computer stays silent. Speakers and headphones each keep their own volume, so an output left very low is raised to the minimum while a sound plays, and then set back. `sounds/uninstall.sh` removes them.

## Extras: fzf, lazygit, tmux, bat

![Terminal with the extras](screenshots/light/terminal.jpg)

Omarchy does not color these four. Without the extras lazygit marks the selected line in blue under the body text (1.3:1) and fzf's current line is dark grey (1.1:1); with them every line stays at 7:1 or more.

```bash
~/.config/omarchy/themes/colored-pencils-theme/extras/install.sh             # every one that is installed
~/.config/omarchy/themes/colored-pencils-theme/extras/install.sh fzf lazygit # only these
~/.config/omarchy/themes/colored-pencils-theme/extras/install.sh --list      # what is available
~/.config/omarchy/themes/colored-pencils-theme/extras/uninstall.sh           # undo everything
```

- They follow the theme: light colors under Colored Pencils, night colors under Colored Pencils Night, and nothing under any other theme (a theme-set hook switches them, and reloads running tmux servers).
- What it changes: a marked block in `~/.bashrc` and in tmux.conf, one file in `~/.config/uwsm/env.d/`, one hook in `~/.config/omarchy/hooks/theme-set.d/`, two bat themes. Each edited file is backed up as `.bak.<time>` first.
- New terminals pick the colors up at once; programs started from the menu after the next login.
- The files in `extras/light/` and `extras/night/` are generated from the two `colors.toml` files by `tools/make-extras.py`.

## Screensaver

![Screensaver](screensaver/preview.jpg)

A matching screensaver: the drone artwork with a live clock, date, battery, Wi-Fi, weather and now-playing card. It replaces Omarchy's ASCII screensaver and keeps its idle timeout, waits while a video is playing, and leaves Omarchy's lock screen untouched.

```bash
~/.config/omarchy/themes/colored-pencils-theme/screensaver/install.sh
```

The installer also adds the `colored-pencils-screensaver` command:

```bash
colored-pencils-screensaver status             # running? which settings?
colored-pencils-screensaver preview            # show it now
colored-pencils-screensaver set clock 24h      # change a setting, applied live
colored-pencils-screensaver set weather false  # never contact the weather service
colored-pencils-screensaver keys               # every setting with its default
colored-pencils-screensaver disable            # give Omarchy its own screensaver back
colored-pencils-screensaver enable             # switch it on again
colored-pencils-screensaver uninstall          # remove it completely
```

### Settings

Settings live in `~/.config/colored-pencils-screensaver/config.json`. Every key is optional; a change is picked up while it runs. A complete example:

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

| Key | Default | Meaning |
|---|---|---|
| `timeout` | Omarchy's | Seconds of inactivity before it appears |
| `clock` | `12h` | `12h` or `24h` |
| `showDate`, `showBattery`, `showNetwork` | `true` | Show the date, battery level and Wi-Fi state |
| `weather` | `true` | `false` never contacts wttr.in and hides the weather |
| `weatherLocation` | Omarchy's weather location | City for the weather |
| `weatherUnits` | `metric` | `metric` or `imperial` |
| `weatherRefreshMinutes` | `30` | Minutes between updates, at least 10 |
| `showMedia` | `true` | Show the now-playing card |
| `mediaControls` | `true` | Make the music buttons work (see below) |
| `wakeSeconds` | `6` | Seconds of quiet before it gives way after being woken for the controls |

### Music controls

The previous / play-pause / next pencil buttons control the player that is playing (any MPRIS player: Spotify, a browser tab, mpv…). While music plays, the first mouse move or click does not close the screensaver: the pointer appears and the buttons can be clicked. It gives way after `wakeSeconds` without input, on a click anywhere else, or on any key. Without music, any input closes it at once. With `mediaControls` set to `false` the buttons are only drawn and any input closes it.

### Weather

The weather comes from wttr.in for `weatherLocation`, or for the location Omarchy's weather uses; only the city name is sent. The last result is kept in `~/.cache/colored-pencils-screensaver/weather.json`: offline, the screensaver shows it dimmed, or "Weather offline" when there is none yet. Without curl the weather is simply left out — the rest works as usual.

## Install and uninstall safety

Every install script checks what it needs before it changes anything, backs up each file it edits, and puts everything back if a step fails halfway:

- `screensaver/install.sh` checks for Quickshell (`qs`), jq and a systemd user session, and that `~/.config/omarchy/shell.json` is valid. Run again, it updates the files and keeps the screensaver on or off as it was (`--enable` switches it on, `--no-start` installs only).
- `screensaver/uninstall.sh` lists everything it will remove and asks first (`-y` skips the question), backs up `~/.config/omarchy/shell.json` and gives Omarchy its screensaver timeout back.
- `extras/install.sh` and `extras/uninstall.sh` work the same way; uninstalling removes only the marked blocks and files they added.
- `variants/install-night.sh` copies the variant in one step; `variants/uninstall-night.sh` never leaves the desktop on a theme that no longer exists.

## Wallpapers

All eight 2560×1600 wallpapers were AI-generated by the author and content-aware resized to fill 16:10 screens without cropping or squeezing the artwork or its lettering. The cyberpunk drone, `1-ion-drone-sketch.jpg`, is the default. Switch with Super + Ctrl + Space.

| | Colored Pencils | Colored Pencils Night | Best for |
|---|---|---|---|
| `1-ion-drone-sketch.jpg` — colored-pencil sketch | ![1](screenshots/wallpapers/light-1.jpg) | ![1, night](screenshots/wallpapers/night-1.jpg) | Everyday desktop: the palette comes from it, and windows on the left leave the drone and city in view |
| `2-ion-drone-blueprint.jpg` — blueprint card | ![2](screenshots/wallpapers/light-2.jpg) | ![2, night](screenshots/wallpapers/night-2.jpg) | Screen sharing and presentations: the boldest outlines, readable when scaled down |
| `3-nuclear-submarine-blueprint.jpg` — nuclear submarine blueprint | ![3](screenshots/wallpapers/light-3.jpg) | ![3, night](screenshots/wallpapers/night-3.jpg) | Long writing and coding sessions: the calmest, with the most open paper behind text |
| `4-anti-gravity-drone-concept.jpg` — anti-gravity drone concept sheet | ![4](screenshots/wallpapers/light-4.jpg) | ![4, night](screenshots/wallpapers/night-4.jpg) | A clean desk with floating windows: the lightest and most open |
| `5-arleigh-burke-destroyer-blueprint.jpg` — Arleigh Burke-class Aegis destroyer blueprint poster | ![5](screenshots/wallpapers/light-5.jpg) | ![5, night](screenshots/wallpapers/night-5.jpg) | Tiled windows on the right: the ship, its specs and the side view stay in view on the left |
| `6-f-16v-viper-blueprint.jpg` — F-16V Fighting Falcon technical blueprint | ![6](screenshots/wallpapers/light-6.jpg) | ![6, night](screenshots/wallpapers/night-6.jpg) | A busy, detailed desktop: the most line work, full of views, dimensions and the loadout |
| `7-b-52-stratofortress-blueprint.jpg` — B-52 Stratofortress blueprint poster | ![7](screenshots/wallpapers/light-7.jpg) | ![7, night](screenshots/wallpapers/night-7.jpg) | A strip of windows along the bottom: the bomber fills the upper half and stays in view |
| `8-maya-class-destroyer-blueprint.jpg` — Maya-class Aegis destroyer blueprint poster | ![8](screenshots/wallpapers/light-8.jpg) | ![8, night](screenshots/wallpapers/night-8.jpg) | A colorful desktop: sunset, skyline and sea around the ship, with quieter paper in the lower half |

The screensaver artwork was AI-generated by the author as well; its clock, date, status and music text were painted out so they can be drawn live.

## Troubleshooting

**"Quickshell not found" when installing the screensaver** — Omarchy's own shell runs on Quickshell, so `qs` is normally there. Check with `command -v qs`; if it is missing, `omarchy pkg add quickshell`. The installer stops before changing anything.

**The screensaver never appears**
- `colored-pencils-screensaver status` shows whether the service runs and the timeout it uses.
- Omarchy's screensaver toggle (`omarchy toggle screensaver`) and stay-awake mode (`omarchy toggle idle`) hold it back, as Omarchy's own screensaver would be.
- A playing video, or any program holding an idle inhibitor, keeps it away on purpose.
- A tool that switches idle off altogether (screen-lock blockers, caffeine-style apps) stops it as well.
- `colored-pencils-screensaver preview` shows whether it draws at all; `journalctl --user -u colored-pencils-screensaver` shows its errors.

**The weather is empty**
- No weather row: `weather` is `false`, or curl is not installed.
- "Weather offline": no network and nothing cached yet; it fills in on the next refresh.
- Dimmed weather: the last result from the cache, waiting for the network.
- Wrong city: set `weatherLocation`. Test the service with `curl "https://wttr.in/Lisbon?format=%t|%C"`.

**Boxes or the wrong font** — the theme expects Noto Sans CJK SC: `fc-list | grep "Noto Sans CJK SC"`, and if nothing shows, `omarchy pkg add noto-fonts-cjk`. Set the terminal font with `omarchy font set "Noto Sans Mono CJK SC"`. The screensaver brings its own Kalam and Tomorrow fonts (SIL OFL, in `screensaver/fonts/`); song titles in Chinese or Japanese fall back to Noto Sans CJK.

**The extras do not show** — open a new terminal (or log in again for apps started from the menu). `ls -l ~/.local/share/colored-pencils-extras/current` shows which colors are active: `light`, `night`, or `none` under other themes.

## Starship prompt

Starship uses terminal color names, so it follows the theme. A matching setup:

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

## Checking changes

`tools/check.sh` checks the repository: every TOML and JSON file parses, every text color meets its contrast target on every surface, the wallpapers are 2560×1600, every file the READMEs mention exists, the four READMEs mention the same files, the generated extras are up to date, and the shell scripts pass `bash -n` and ShellCheck. GitHub runs it on every push (`.github/workflows/check.yml`).
