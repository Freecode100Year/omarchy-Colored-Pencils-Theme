#!/usr/bin/env python3
"""Render the screensaver's clock glyphs as colored-pencil sprites.

Each glyph of the Tomorrow typeface (cut corners, like the clock in the
artwork) is slanted, filled with a light gradient wash and three layers of
pencil hatching (cyan-blue at the top to magenta at the bottom), then
outlined with navy pencil lines that run a little past every corner.

    python3 render-clock.py <fonts dir> <sprites dir>

Writes clock-<name>.png for 0-9, colon, am, pm and pause.png, and prints
the advance table that shell.qml uses to lay the digits out.
"""
import math
import random
import sys

import numpy as np
from fontTools.pens.recordingPen import RecordingPen
from fontTools.ttLib import TTFont
from PIL import Image, ImageDraw, ImageFilter

FONTS, OUT = sys.argv[1], sys.argv[2]
SS = 3                 # supersampling factor while drawing
R = 2                  # sprite pixels per design unit (1672x1045 design space)
SKEW = math.tan(math.radians(6))
NAVY = (22, 38, 118)
HEIGHT = 128            # digit height in design units (the artwork's clock)


def lerp(a, b, t):
    return tuple(a[i] + (b[i] - a[i]) * t for i in range(3))


def hexrgb(h):
    return tuple(int(h[i:i + 2], 16) for i in (1, 3, 5))


def gradient(stops, t):
    t = min(1, max(0, t))
    for (p0, c0), (p1, c1) in zip(stops, stops[1:]):
        if t <= p1:
            return lerp(c0, c1, (t - p0) / (p1 - p0))
    return stops[-1][1]


DIGIT_STOPS = [(0.0, hexrgb("#1878e6")), (0.2, hexrgb("#1846c2")), (0.45, hexrgb("#1f32a0")),
               (0.68, hexrgb("#5a2fc0")), (0.86, hexrgb("#b236cc")), (1.0, hexrgb("#e43ad0"))]
AMPM_STOPS = [(0.0, hexrgb("#1a66d8")), (0.6, hexrgb("#1f47bd")), (1.0, hexrgb("#4a3cc0"))]
PAUSE_STOPS = [(0.0, hexrgb("#5b4fd0")), (0.5, hexrgb("#7642c0")), (1.0, hexrgb("#8d3fc8"))]


def contours(font, ch):
    """Glyph outline as lists of points in font units (curves flattened)."""
    gs = font.getGlyphSet()
    name = font.getBestCmap()[ord(ch)]
    pen = RecordingPen()
    gs[name].draw(pen)
    out, cur = [], []
    for op, args in pen.value:
        if op == "moveTo":
            cur = [args[0]]
        elif op == "lineTo":
            cur.append(args[0])
        elif op == "qCurveTo":
            p0 = cur[-1]
            pts = list(args)
            # split implied on-curve points
            segs = []
            for i in range(len(pts) - 1):
                c = pts[i]
                e = pts[i + 1] if i == len(pts) - 2 else ((pts[i][0] + pts[i + 1][0]) / 2, (pts[i][1] + pts[i + 1][1]) / 2)
                segs.append((c, e))
            for c, e in segs:
                for k in range(1, 7):
                    t = k / 6
                    cur.append(((1 - t) ** 2 * p0[0] + 2 * (1 - t) * t * c[0] + t * t * e[0],
                                (1 - t) ** 2 * p0[1] + 2 * (1 - t) * t * c[1] + t * t * e[1]))
                p0 = e
        elif op == "curveTo":
            p0 = cur[-1]
            c1, c2, e = args
            for k in range(1, 9):
                t = k / 8
                cur.append(tuple((1 - t) ** 3 * p0[i] + 3 * (1 - t) ** 2 * t * c1[i] + 3 * (1 - t) * t * t * c2[i] + t ** 3 * e[i] for i in range(2)))
        elif op in ("closePath", "endPath"):
            if len(cur) > 2:
                out.append(cur)
            cur = []
    return out, gs[name].width


def render(font, ch, height_du, sx, stops, outline_w, hatch_w, seed, wash=0.30, polys=None, advance=None, skew=SKEW, highlight=False):
    """Draw one glyph; height_du is the digit height in design units."""
    rnd = random.Random(seed)
    if polys is None:
        polys, advance = contours(font, ch)
        ref = font["OS/2"].sCapHeight or 700
    else:
        ref = 1000
    k = height_du * R / ref                    # font units -> sprite px
    H = height_du * R
    pad_l = int(10 * R)
    pad_r = int(10 * R + H * skew)
    pad_v = int(8 * R)
    W = int(advance * k * sx) + pad_l + pad_r
    Hc = int(H) + 2 * pad_v

    def tf(p):                                  # font units -> supersampled canvas px
        x, y = p[0] * k * sx, p[1] * k
        x += y * skew
        return ((pad_l + x) * SS, (pad_v + H - y) * SS)

    shapes = [[tf(p) for p in c] for c in polys]
    big = (W * SS, Hc * SS)

    # glyph mask (even-odd over all contours)
    mask = np.zeros(big[::-1], bool)
    for s in shapes:
        m = Image.new("1", big, 0)
        ImageDraw.Draw(m).polygon(s, fill=1)
        mask ^= np.asarray(m)
    mask_img = Image.fromarray((mask * 255).astype(np.uint8))
    clip = np.asarray(mask_img.filter(ImageFilter.MaxFilter(2 * SS + 1))) / 255.0

    ys = np.arange(big[1])[:, None].repeat(big[0], 1)
    tgrid = (ys / SS - pad_v) / H

    # 1. light wash
    wash_rgb = np.zeros(big[::-1] + (3,))
    for i in range(3):
        col = np.array([gradient(stops, t)[i] for t in np.linspace(-0.05, 1.05, 256)])
        wash_rgb[..., i] = np.interp(tgrid, np.linspace(-0.05, 1.05, 256), col)
    layers = [np.dstack([wash_rgb, mask * 255 * wash])]

    # 2. hatching: three directions, broken strokes, jittered colour
    hatch = Image.new("RGBA", big, (0, 0, 0, 0))
    d = ImageDraw.Draw(hatch)
    diag = math.hypot(*big)
    for angle, spacing, amin, amax in [(57, 2.1, 215, 255), (38, 3.6, 170, 240), (-35, 6.5, 90, 160)]:
        a = math.radians(angle)
        ux, uy = math.cos(a), -math.sin(a)          # stroke direction
        nx, ny = -uy, ux                            # step between strokes
        off = -diag
        while off < diag:
            off += spacing * R * SS * rnd.uniform(0.7, 1.3)
            cx, cy = big[0] / 2 + nx * off, big[1] / 2 + ny * off
            t = -diag
            while t < diag:
                seg = rnd.uniform(8, 30) * R * SS
                gap = rnd.uniform(0, 6) * R * SS
                x0, y0 = cx + ux * t, cy + uy * t
                x1, y1 = cx + ux * (t + seg), cy + uy * (t + seg)
                tm = ((y0 + y1) / 2 / SS - pad_v) / H
                col = gradient(stops, tm + rnd.uniform(-0.06, 0.06))
                j = rnd.uniform(-55, 28)
                col = tuple(int(max(0, min(255, c + j))) for c in col)
                if highlight and tm < 0.5 and rnd.random() < 0.35 * (1 - tm / 0.5):
                    col = hexrgb(rnd.choice(["#22b2f4", "#3cc4f7", "#1a9ae8"]))
                d.line([(x0, y0), (x1, y1)], fill=col + (rnd.randint(amin, amax),),
                       width=max(1, int(rnd.uniform(0.75, 1.25) * hatch_w * R * SS)))
                t += seg + gap
    h = np.asarray(hatch).astype(float)
    h[..., 3] *= clip
    layers.append(h)

    # 3. outline: every edge drawn as a pencil line running past its corners
    line = Image.new("RGBA", big, (0, 0, 0, 0))
    d = ImageDraw.Draw(line)
    for s in shapes:
        n = len(s)
        for i in range(n):
            (x0, y0), (x1, y1) = s[i], s[(i + 1) % n]
            L = math.hypot(x1 - x0, y1 - y0)
            if L < 0.5 * SS:
                continue
            ux, uy = (x1 - x0) / L, (y1 - y0) / L
            long = L > 5 * R * SS
            o0 = rnd.uniform(1.0, 4.5) * R * SS if long else 0
            o1 = rnd.uniform(1.0, 4.5) * R * SS if long else 0
            for w, alpha, jit in [(outline_w, 235, 0.0), (outline_w * 0.55, 140, 0.7)]:
                jx, jy = rnd.uniform(-jit, jit) * R * SS, rnd.uniform(-jit, jit) * R * SS
                d.line([(x0 - ux * o0 + jx, y0 - uy * o0 + jy), (x1 + ux * o1 + jx, y1 + uy * o1 + jy)],
                       fill=NAVY + (alpha,), width=max(1, int(w * R * SS)))
    layers.append(np.asarray(line).astype(float))

    img = Image.new("RGBA", big, (0, 0, 0, 0))
    for layer in layers:
        img = Image.alpha_composite(img, Image.fromarray(np.clip(layer, 0, 255).astype(np.uint8), "RGBA"))
    img = img.resize((W, Hc), Image.LANCZOS)
    return img, {"advance": round(advance * k * sx / R, 2), "padL": pad_l / R, "padV": pad_v / R,
                 "w": W / R, "h": Hc / R}


def main():
    digits = TTFont(f"{FONTS}/Tomorrow-SemiBold.ttf")
    letters = TTFont(f"{FONTS}/Tomorrow-Medium.ttf")
    metrics = {}
    for i, ch in enumerate("0123456789"):
        name = ch
        img, m = render(digits, ch, HEIGHT, 0.86, DIGIT_STOPS, 2.0, 1.2, seed=100 + i, wash=0.50, highlight=True)
        img.save(f"{OUT}/clock-{name}.png", optimize=True)
        metrics[name] = m
    # colon: two squares centred on the digits, as in the artwork
    sq = [[(100, 680), (255, 680), (255, 835), (100, 835)], [(100, 260), (255, 260), (255, 415), (100, 415)]]
    img, m = render(None, None, HEIGHT, 0.86, DIGIT_STOPS, 2.0, 1.1, seed=150, polys=sq, advance=355, wash=0.50, highlight=True)
    img.save(f"{OUT}/clock-colon.png", optimize=True)
    metrics["colon"] = m
    for i, word in enumerate(["AM", "PM"]):
        polys, adv = [], 0
        for ch in word:
            c, w = contours(letters, ch)
            polys += [[(x + adv, y) for x, y in cc] for cc in c]
            adv += w
        img, m = render(letters, None, 42, 0.82, AMPM_STOPS, 1.3, 0.7, seed=200 + i,
                        polys=[[(x * 1000 / (letters['OS/2'].sCapHeight or 700), y * 1000 / (letters['OS/2'].sCapHeight or 700)) for x, y in c] for c in polys],
                        advance=adv * 1000 / (letters['OS/2'].sCapHeight or 700), wash=0.55)
        img.save(f"{OUT}/clock-{word.lower()}.png", optimize=True)
        metrics[word.lower()] = m
    # pause: two bars, in the play button's violet
    bar = [[(0, 0), (300, 0), (300, 1000), (0, 1000)], [(520, 0), (820, 0), (820, 1000), (520, 1000)]]
    img, m = render(None, None, 20, 1.0, PAUSE_STOPS, 0.9, 0.55, seed=300, polys=bar, advance=820, wash=0.45, skew=0)
    img.save(f"{OUT}/pause.png", optimize=True)
    metrics["pause"] = m
    for k, v in metrics.items():
        print(k, v)


if __name__ == "__main__":
    main()
