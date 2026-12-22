#!/usr/bin/env python3
"""Render the intro videos: each wallpaper draws itself on blank paper.

  tools/render-intros.py                    render every wallpaper, light and night
  tools/render-intros.py backgrounds/7-*    render only these
  tools/render-intros.py --stills DIR FILE  write a few frames as PNG instead

A neon stroke crosses the empty paper, the outlines sketch themselves outward
from it, colored-pencil hatching fills in the color while the camera settles,
and a last neon sheen passes over the finished drawing. The last frames are the
wallpaper itself, so the video hands over to the still without a jump.
Needs numpy, Pillow and ffmpeg.
"""
import math, os, subprocess, sys
from concurrent.futures import ProcessPoolExecutor
from pathlib import Path
import numpy as np
from PIL import Image, ImageFilter

FPS, SECONDS = 60, 5.6
N = round(FPS * SECONDS)
W, H = 2560, 1600
ANGLE = math.radians(-31)                 # the direction the pencil hatching runs
MAGENTA, CYAN = np.array([255, 45, 150], np.float32), np.array([20, 190, 255], np.float32)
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

    # Outlines: small patches, each sketched along its own line direction,
    # starting where the opening stroke passes and spreading outward.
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
    off = np.abs(vv - (vv.max() * .5)) / (vv.max() * .5)
    offc = off[np.ix_(cyc, cxc)][iy, ix]
    prog = u / u.max()
    progc = prog[np.ix_(cyc, cxc)][iy, ix]
    t_line = .55 + .55 * progc + 1.0 * offc + .45 * jy[iy, ix] + .34 * along + .05 * (noise(rng, 9, 9) - .5)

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
    t_col = (1.75 + 1.25 * (.55 * prog + .45 * off) + .55 * r + .30 * pos + .07 * edge ** 2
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
    S.update(art=art, paper=paper.astype(f32), line=line, tl=t_line.astype(f32), tc=t_col.astype(f32), neon=neon,
             night=night, u=prog.astype(f32), v=(vv - vv.max() * .5).astype(f32), wob=wob.astype(f32),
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
    # The opening stroke: a tapered line racing along the hatching direction.
    head = -.05 + 1.2 * float(ss(.08, .95, np.float32(t)))
    back = head - S["u"]
    if t < 1.9:
        width = 5.5 * ss(0, .08, back) + .1
        life = np.where(back > 0, np.exp(-back * 1.1), 0) * (1 - ss(1.0, 1.8, np.float32(t)))
        st = np.clip(width + 1 - np.abs(S["v"] + S["wob"] * .35), 0, 1) * life
        g = np.maximum(g, st)
    # The closing sheen: a slanted light crossing the finished lines.
    sw = -.25 + 1.5 * float(ss(3.95, 5.15, np.float32(t)))
    if t > 3.9:
        sh = np.exp(-((S["u"] - sw) / .075) ** 2)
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
    out = Image.fromarray(np.clip(img, 0, 255).astype(np.uint8))
    z = 1 + .07 * (1 - float(ss(.0, 4.9, np.float32(t))))
    if z > 1.00005:
        w, h = W / z, H / z
        out = out.transform((W, H), Image.AFFINE, (1 / z, 0, (W - w) / 2, 0, 1 / z, (H - h) / 2), Image.BICUBIC)
    return np.asarray(out)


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
        for t in (.45, .9, 1.4, 2.0, 2.5, 3.0, 3.6, 4.5, 5.5):
            Image.fromarray(frame(round(t * FPS))).save(Path(args[1]) / f"{Path(args[2]).stem}-{t:.2f}.png")
        return
    root = Path(__file__).resolve().parent.parent
    files = args or sorted(map(str, [*root.glob("backgrounds/*.jpg"), *root.glob("variants/*/backgrounds/*.jpg")]))
    with ProcessPoolExecutor(int(os.environ.get("JOBS", "6"))) as ex:
        for r in ex.map(render, files):
            print(r, flush=True)


if __name__ == "__main__":
    main()
