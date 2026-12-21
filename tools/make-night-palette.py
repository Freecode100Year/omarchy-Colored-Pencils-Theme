#!/usr/bin/env python3
"""Work out the night variant's colors.toml.

Hues come from the night wallpapers (the artwork redrawn on deep indigo
paper): neon magenta 315-330°, sky blue 195-210°, violet 255-285°, sunset
15°. For every text color the lightness is raised just until it reaches its
contrast target against every surface text sits on: paper, cursor line, code
block / status bar, and the pink selection. Prints the result; the committed
variants/night/colors.toml is this output plus comments.
"""
import colorsys

def hexrgb(h): h = h.lstrip('#'); return tuple(int(h[i:i+2], 16) / 255 for i in (0, 2, 4))
def lum(c):
    f = lambda v: v / 12.92 if v <= 0.04045 else ((v + 0.055) / 1.055) ** 2.4
    r, g, b = (f(v) for v in c); return 0.2126 * r + 0.7152 * g + 0.0722 * b
def contrast(a, b):
    la, lb = sorted((lum(hexrgb(a)), lum(hexrgb(b))), reverse=True); return (la + 0.05) / (lb + 0.05)
def hsl(h, s, l):
    r, g, b = colorsys.hls_to_rgb(h / 360, l, s); return '#%02x%02x%02x' % tuple(round(v * 255) for v in (r, g, b))

surfaces = {
    'background': '#211a3c',          # the night paper, sampled from the wallpapers
    'dark_background': '#1c1634',     # code blocks, status bar
    'darker_background': '#171129',   # cards
    'lighter_background': '#2a2149',  # cursor line
    'selection': '#3e1d4a',           # a pink pencil wash on the indigo
}
text_on = ['background', 'dark_background', 'lighter_background', 'selection']

def solve(h, s, target):
    for i in range(300, 1000):
        c = hsl(h, s, i / 1000)
        if min(contrast(c, surfaces[k]) for k in text_on) >= target: return c
    raise SystemExit(f'no lightness reaches {target} for hue {h}')

roles = {  # name: (hue, saturation, contrast target)
    'foreground': (322, 0.80, 10.0),         # neon magenta pencil, lightened: body text
    'dark_foreground': (318, 0.55, 7.0),
    'light_foreground': (325, 0.85, 11.0),
    'bright_foreground': (328, 0.90, 13.0),  # cursor
    'accent': (198, 0.85, 7.0),               # drone thruster sky blue
    'muted': (275, 0.30, 7.0),                # violet-grey comments
    'red': (352, 0.85, 7.0), 'yellow': (42, 0.80, 7.0), 'green': (160, 0.65, 7.0),
    'cyan': (190, 0.80, 7.0), 'blue': (220, 0.90, 7.0), 'magenta': (276, 0.85, 7.0),
    'orange': (20, 0.85, 7.0), 'brown': (15, 0.35, 7.0),
    'bright_red': (340, 0.85, 7.0), 'bright_yellow': (55, 0.75, 7.0), 'bright_green': (130, 0.60, 7.0),
    'bright_cyan': (175, 0.75, 7.0), 'bright_blue': (240, 0.90, 7.0), 'bright_magenta': (296, 0.80, 7.0),
}
out = dict(surfaces)
for name, (h, s, t) in roles.items():
    out[name] = solve(h, s, t)
for k, v in out.items():
    worst = '' if k in surfaces else '  # %.1f:1' % min(contrast(v, surfaces[x]) for x in text_on)
    print(f'{k} = "{v}"{worst}')
