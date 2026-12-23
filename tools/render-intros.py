#!/usr/bin/env python3
"""Render the intro videos: each wallpaper draws itself out of Omarchy's logo.

  tools/render-intros.py                    render every wallpaper, light and night
  tools/render-intros.py backgrounds/7-*    render only these
  tools/render-intros.py --stills DIR FILE  write a few frames as PNG instead

Neon blocks fly in and build Omarchy's square logo in the middle of the empty
paper, where and as large as Omarchy shows it while shutting down. It lights up
and sends out square shock waves in its own shape; the outlines sketch
themselves behind them, colored-pencil hatching fills in the color while the
camera settles, and a last square sheen runs outward over the finished drawing. The last frames are the
wallpaper itself, so the video hands over to the still without a jump.
Needs numpy, Pillow and ffmpeg.
"""
import math, os, subprocess, sys
from concurrent.futures import ProcessPoolExecutor
from pathlib import Path
import tomllib
import numpy as np
from PIL import Image, ImageFilter
import logo

FPS, SECONDS = 60, 5.6
N = round(FPS * SECONDS)
W, H = 2560, 1600
ANGLE = math.radians(-31)                 # the direction the pencil hatching runs
MAGENTA, CYAN = np.array([255, 45, 150], np.float32), np.array([20, 190, 255], np.float32)
LIT = .92                                 # the logo is complete and lights up
f32 = np.float32
S = {}                                    # per-process layers


def ss(a, b, x):
    x = np.clip((x - a) / (b - a), 0, 1)
    return x * x * (3 - 2 * x)


def blur(a, r):
    """Gaussian blur of a 0..1 plane, done small when the radius allows it."""
    k = max(1, int(r // 3))
    im = Image.fromarray(np.clip(a * 255, 0, 255).astype(np.uint8))
    if k > 1:
        im = im.resize((W // k, H // k), Image.BOX)
    im = im.filter(ImageFilter.GaussianBlur(r / k))
    if k > 1:
        im = im.resize((W, H), Image.BILINEAR)
    return np.asarray(im, f32) / 255


def noise(rng, sx, sy):
    """Smooth 0..1 noise with features about sx by sy pixels."""
    g = rng.random((H // sy + 3, W // sx + 3), f32)
    im = Image.fromarray((g * 255).astype(np.uint8)).resize((W, H), Image.BICUBIC)
    return np.asarray(im, f32) / 255


def setup(path):
    rng = np.random.default_rng(int(Path(path).name.split("-")[0]) * 7 + 1)
    art = np.asarray(Image.open(path).convert("RGB"), f32)
    luma = art @ np.array([.299, .587, .114], f32)
    # The paper is the most common tone; night versions are light on dark.
    small = np.asarray(Image.open(path).convert("RGB").resize((320, 200), Image.BOX)).reshape(-1, 3)
    q = (small // 10).astype(int)
    key = q[:, 0] * 1024 + q[:, 1] * 32 + q[:, 2]
    v, c = np.unique(key, return_counts=True)
    tone = small[key == v[c.argmax()]].mean(0).astype(f32)
    night = tone.mean() < 110
    dev = np.abs(art - tone).max(2) / 255
    ink = ss(.10, .22, blur(np.clip(dev, 0, 1), 7))
    # Blank paper: the same tone, with grain as strong as the wallpaper's own.
    grain = noise(rng, 26, 7) * .5 + noise(rng, 13, 4) * .35 + noise(rng, 5, 3) * .15
    grain = grain - np.roll(grain, (3, 2), (0, 1))
    blank = ink < .05
    want = (luma - blur(luma / 255, 12) * 255)[blank].std() if blank.any() else 4
    grain *= want / max(grain.std(), 1e-3)
    paper = tone + grain[..., None]

    tl = tone @ np.array([.299, .587, .114], f32)
    d = (luma - tl) if night else (tl - luma)
    line = ss(.22, .5, d / (255 - tl if night else tl))

    y, x = np.mgrid[0:H, 0:W].astype(f32)
    ca, sa = math.cos(ANGLE), math.sin(ANGLE)
    u, vv = x * ca + y * sa, -x * sa + y * ca          # along and across the hatching
    u, vv = u - u.min(), vv - vv.min()

    # Distance from the middle in squares, like the logo: 1 at the left and right edges.
    sq = np.maximum(np.abs(x + .5 - W / 2), np.abs(y + .5 - H / 2)) / (W / 2)
    under = 1 - ss(.074, .10, sq)                      # what lies behind the logo waits for it to go

    # Outlines: small patches, each sketched along its own line direction,
    # starting as the logo's square wave passes.
    cell = 84
    gw, gh = W // cell + 3, H // cell + 3
    jx, jy = rng.random((gh, gw), f32), rng.random((gh, gw), f32)
    wx = x + (noise(rng, 90, 90) - .5) * 90
    wy = y + (noise(rng, 90, 90) - .5) * 90
    ix, iy = (wx / cell + 1).astype(int).clip(0, gw - 1), (wy / cell + 1).astype(int).clip(0, gh - 1)
    gy, gx = np.gradient(blur(luma / 255, 2))
    jxx, jyy, jxy = blur(np.clip(gx * gx * 40, 0, 1), 30), blur(np.clip(gy * gy * 40, 0, 1), 30), blur(np.clip(gx * gy * 20 + .5, 0, 1), 30) - .5
    th = .5 * np.arctan2(4 * jxy, jxx - jyy) + math.pi / 2
    cyc = np.clip(((np.arange(gh) - .5) * cell), 0, H - 1).astype(int)
    cxc = np.clip(((np.arange(gw) - .5) * cell), 0, W - 1).astype(int)
    tc = th[np.ix_(cyc, cxc)] + (jx > .5) * math.pi
    a = tc[iy, ix]
    fx, fy = wx / cell + 1 - ix - .5, wy / cell + 1 - iy - .5
    along = np.clip((fx * np.cos(a) + fy * np.sin(a)) / 1.3 + .5, 0, 1)
    sqc = sq[np.ix_(cyc, cxc)][iy, ix]
    prog = u / u.max()
    t_line = LIT + .06 + 1.05 * sqc + .85 * under + .45 * jy[iy, ix] + .34 * along + .05 * (noise(rng, 9, 9) - .5)

    # Color: slanted pencil strokes laid side by side, zigzagging back and forth.
    wob = (noise(rng, 300, 300) - .5) * 60 + (noise(rng, 40, 40) - .5) * 9
    bw, bl = 21, 560
    band = ((vv + wob) / bw).astype(int)
    shift = rng.random(band.max() + 2)[band] * bl
    seg = ((u + shift) / bl).astype(int)
    pos = (u + shift) / bl - seg
    pos = np.where(band % 2, 1 - pos, pos)
    r = rng.random((band.max() + 2, seg.max() + 2), f32)[band, seg]
    edge = np.abs((vv + wob) / bw - band - .5) * 2
    t_col = (1.72 + 1.28 * sq + .45 * under + .55 * r + .30 * pos + .07 * edge ** 2
             + .16 * (noise(rng, 3, 3) - .5))
    neon = (MAGENTA * (1 - prog[..., None]) + CYAN * prog[..., None]).astype(f32)

    # Pencil shavings thrown off by the strokes.
    n = 2600
    px, py = rng.random(n) * W, rng.random(n) * H
    pi = (py.astype(int), px.astype(int))
    born = np.where(rng.random(n) < .35, t_line[pi], t_col[pi]) + .02
    hue = art[pi]
    sat = hue.max(1) - hue.min(1)
    hue = np.where((sat > 60)[:, None], hue, neon[pi])
    # The logo: its blocks in the order they arrive, clockwise from the top.
    colors = tomllib.loads((Path(path).resolve().parent.parent / "colors.toml").read_text())
    shades = logo.bands(colors["accent"])
    if night:                                          # made for black: lift the two dark ones off indigo
        shades[3:] = shades[3:] * .45 + shades[2] * .55 * np.array([[1], [.75]], f32)
    cells = np.argwhere(logo.GRID)
    cy, cx = (cells[:, 0] - 7) * logo.BLOCK, (cells[:, 1] - 7) * logo.BLOCK
    turn = (np.arctan2(cx, -cy) / (2 * math.pi)) % 1
    m = len(cells)
    land = .34 + .46 * turn + .08 * rng.random(m)
    away = np.arctan2(cy, cx) - 1.5 + rng.normal(0, .35, m)
    S["logo"] = dict(x=cx, y=cy, land=land, away=away, far=rng.uniform(500, 1250, m), leave=1.95 + .55 * rng.random(m),
                     rgb=shades[np.array(logo.BAND)[cells[:, 0]]],
                     neon=(MAGENTA * (1 - turn[:, None]) + CYAN * turn[:, None]), field=logo.field(16, 17).astype(f32))
    around = ((np.arctan2(x + .5 - W / 2, H / 2 - y - .5) / (2 * math.pi)) % 1)[..., None]
    around = .5 - .5 * np.cos(2 * math.pi * around)    # no seam where the turn ends
    S["ring"] = (MAGENTA * (1 - around) + CYAN * around).astype(f32)
    S.update(art=art, paper=paper.astype(f32), line=line, tl=t_line.astype(f32), tc=t_col.astype(f32), neon=neon,
             night=night, sq=sq.astype(f32),
             p=(px, py, born, hue, rng.normal(0, 1, (n, 2)), rng.random(n)))


def shavings(img, t):
    px, py, born, hue, vel, size = S["p"]
    age = t - born
    m = (age > 0) & (age < .75)
    if not m.any():
        return
    a = age[m]
    cx = px[m] + vel[m, 0] * 150 * a + 60 * a
    cy = py[m] + (vel[m, 1] * 90 - 130) * a + 620 * a * a
    rad = 1.4 + 2.6 * size[m]
    alpha = (1 - a / .75) ** 1.3
    for dy in range(-4, 5):
        for dx in range(-4, 5):
            X, Y = np.round(cx).astype(int) + dx, np.round(cy).astype(int) + dy
            k = np.clip(rad + .6 - np.hypot(X - cx + .5 * dy, Y - cy), 0, 1) * alpha
            ok = (k > .02) & (X >= 0) & (X < W) & (Y >= 0) & (Y < H)
            if ok.any():
                w = k[ok, None].astype(f32)
                img[Y[ok], X[ok]] = img[Y[ok], X[ok]] * (1 - w) + hue[m][ok] * w


def block(plane, cx, cy, size, value):
    """A square of light centered cx, cy from the middle of the screen."""
    x0, y0 = round(W / 2 + cx - size / 2), round(H / 2 + cy - size / 2)
    n = max(1, round(size))
    part = plane[max(0, y0):max(0, y0 + n), max(0, x0):max(0, x0 + n)]
    np.maximum(part, value, out=part)


def wave(age, speed=1.0):
    """The logo's own outline, growing from its place until it leaves the screen."""
    if not 0 < age < 1.15:
        return None
    z = 1 + 2.2 * age * speed + 24 * (age * speed) ** 2.4
    f = S["logo"]["field"]
    n = len(f)
    k = 16 / logo.BLOCK / z                             # field samples per pixel
    ix = ((np.arange(W) + .5 - W / 2) * k + n / 2).astype(int)
    iy = ((np.arange(H) + .5 - H / 2) * k + n / 2).astype(int)
    ox, oy = (ix >= 0) & (ix < n), (iy >= 0) & (iy < n)
    d = np.full((H, W), 9, f32)
    d[np.ix_(oy, ox)] = np.abs(f[np.ix_(iy[oy], ix[ox])]) * logo.BLOCK * z
    return np.clip(2.2 + 1.1 * z ** .5 - d, 0, 1) * (1 - age / 1.15) ** 1.2


def draw_logo(img, t):
    """The logo and its waves, over the drawing and untouched by the camera."""
    L, night = S["logo"], S["night"]
    if t > 2.75:
        return img
    g = np.zeros((H, W), f32)                           # neon light
    for start, speed, power in ((LIT, 1.0, 1.0), (LIT + .13, .97, .75), (LIT + .30, .95, .5)):
        w = wave(t - start, speed)
        if w is not None:
            g = np.maximum(g, w * power)
    glow = math.exp(-max(0, t - LIT) / .30) if t >= LIT else 0
    for j in range(len(L["x"])):
        x, y, land = L["x"][j], L["y"][j], L["land"][j]
        # In flight: curves in along a spiral, drawn as a streak of blocks.
        for s in range(10):
            a = (land - (t - s * .006)) / .42
            if 0 < a < 1:
                r, th = L["far"][j] * a ** 2.2, L["away"][j] + 1.5 * (1 - a)
                block(g, x + r * math.cos(th), y + r * math.sin(th), 12 + 10 * a, (1 - a) ** .5 * (1 - s / 10))
        if land <= t < L["leave"][j]:
            hot = max(math.exp(-(t - land) / .10), glow)
            c = L["rgb"][j] * (1 - .8 * hot) + (L["neon"][j] * .55 + 255 * .45 if night else L["neon"][j]) * .8 * hot
            x0, y0 = W // 2 + int(x) - 6, H // 2 + int(y) - 6
            img[y0:y0 + 12, x0:x0 + 12] = c
        elif 0 <= t - L["leave"][j] < .28:              # it leaves outward as a spark
            a = (t - L["leave"][j]) / .28
            block(g, x * (1 + 1.6 * a), y * (1 + 1.6 * a), 12 * (1 - a), 1 - a)
    # Halo around the light, and around the logo itself while it stands.
    here = np.zeros((H, W), f32)
    for j in range(len(L["x"])):
        if L["land"][j] <= t < L["leave"][j]:
            block(here, L["x"][j], L["y"][j], 12, 1)
    strength = .45 + .55 * glow
    halo = blur(g, 9) * .9 + blur(g, 30) * .9
    around = (blur(here, 12) * .8 + blur(here, 60) * 1.6 * glow) * strength * (1 - here)
    k = np.clip(g + halo + around, 0, 1)[..., None]
    # Blue and pink run around the logo rather than across the paper.
    neon = S["ring"]
    if night:
        img = img + neon * (np.clip(g + halo * .8 + around, 0, 1.2))[..., None] + 255 * (g ** 3 * .45)[..., None]
    else:
        k *= .95
        img = img * (1 - k) + neon * k
    return img


def frame(i):
    t = i / FPS
    if i >= N - 9:
        return S["art"].astype(np.uint8)
    line, neon, night = S["line"], S["neon"], S["night"]
    dl, dc = t - S["tl"], t - S["tc"]
    a = np.maximum(line * ss(0, .05, dl) * .92, ss(0, .06, dc))
    img = S["paper"] + (S["art"] - S["paper"]) * a[..., None]

    # Neon at the pencil tips: outlines burn brighter than the hatching.
    g = np.where(dl > 0, np.exp(-np.maximum(dl, 0) / .16), 0) * line
    gc = np.where(dc > 0, np.exp(-np.maximum(dc, 0) / .07), 0) * .42
    # The closing sheen: a square of light running outward over the finished lines.
    sw = -.2 + 1.45 * float(ss(3.95, 5.15, np.float32(t)))
    if t > 3.9:
        sh = np.exp(-((S["sq"] - sw) / .06) ** 2)
        g = np.maximum(g, sh * line * (.95 if night else .5))
        gc = np.maximum(gc, sh * (.10 if night else .16))
    glow = np.maximum(g, gc)
    halo = np.clip(blur(np.clip(g, 0, 1), 9) * 1.1 + blur(np.clip(g + gc * .5, 0, 1), 36) * .9, 0, 1)
    if night:
        img += neon * (glow * .85 + halo * .8)[..., None]
        img += 255 * (np.clip(g, 0, 1) ** 3 * .45)[..., None]
    else:
        k = np.clip(glow * .9 + halo * .55, 0, .95)[..., None]
        img = img * (1 - k) + neon * k
    shavings(img, t)
    img = np.clip(img, 0, 255)
    out = Image.fromarray(img.astype(np.uint8))
    z = 1 + .07 * (1 - float(ss(.0, 4.9, np.float32(t))))
    if z > 1.00005:
        w, h = W / z, H / z
        out = out.transform((W, H), Image.AFFINE, (1 / z, 0, (W - w) / 2, 0, 1 / z, (H - h) / 2), Image.BICUBIC)
    return np.clip(draw_logo(np.asarray(out, f32).copy(), t), 0, 255).astype(np.uint8)


def render(path):
    path = Path(path)
    setup(path)
    out = path.parent / "intros" / (path.stem + ".mp4")
    out.parent.mkdir(exist_ok=True)
    tmp = out.with_suffix(".part.mp4")
    p = subprocess.Popen(
        ["ffmpeg", "-v", "error", "-y", "-f", "rawvideo", "-pix_fmt", "rgb24", "-s", f"{W}x{H}", "-r", str(FPS), "-i", "-",
         "-vf", "scale=out_color_matrix=bt709:out_range=tv:flags=accurate_rnd+full_chroma_int,format=yuv420p",
         "-c:v", "libx264", "-profile:v", "high", "-preset", "slow", "-crf", os.environ.get("CRF", "28"), "-threads", "4",
         "-colorspace", "bt709", "-color_primaries", "bt709", "-color_trc", "bt709", "-color_range", "tv",
         "-movflags", "+faststart", str(tmp)], stdin=subprocess.PIPE)
    for i in range(N):
        p.stdin.write(frame(i).tobytes())
    p.stdin.close()
    if p.wait():
        raise SystemExit(f"ffmpeg failed for {path}")
    tmp.replace(out)
    return f"{out}  {out.stat().st_size / 1e6:.1f} MB"


def main():
    args = sys.argv[1:]
    if args and args[0] in ("-h", "--help"):
        return print(__doc__)
    if args and args[0] == "--stills":
        setup(args[2])
        for t in (.3, .6, .9, .98, 1.2, 1.5, 2.0, 2.3, 2.8, 3.6, 4.5, 5.5):
            Image.fromarray(frame(round(t * FPS))).save(Path(args[1]) / f"{Path(args[2]).stem}-{t:.2f}.png")
        return
    root = Path(__file__).resolve().parent.parent
    files = args or sorted(map(str, [*root.glob("backgrounds/*.jpg"), *root.glob("variants/*/backgrounds/*.jpg")]))
    with ProcessPoolExecutor(int(os.environ.get("JOBS", "6"))) as ex:
        for r in ex.map(render, files):
            print(r, flush=True)


if __name__ == "__main__":
    main()
