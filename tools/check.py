#!/usr/bin/env python3
"""Lightweight checks for the theme; run by tools/check.sh and on every push.

  * every TOML file parses; both colors.toml have all keys Omarchy needs
  * every text color is at least 7:1 on every surface text sits on
    (paper, cursor line, code block / status bar, selection), and the shell
    overrides only use colors from their theme's palette
  * every JSON block in the READMEs parses (the configuration examples)
  * wallpapers are 2560x1600 JPEGs, the same set in both variants, and the screenshots the READMEs show exist
  * every file or folder the READMEs mention exists, and the four READMEs
    mention the same ones (so a new feature is not documented in one only)
  * extras/ is up to date with colors.toml (tools/make-extras.py --check)

Only the standard library is used, so it runs anywhere Python 3.11+ does.
"""
import json
import pathlib
import re
import struct
import subprocess
import sys
import tomllib

root = pathlib.Path(__file__).resolve().parent.parent
errors = []


def err(msg):
    errors.append(msg)


# ---- TOML -----------------------------------------------------------------
REQUIRED = ["mode", "accent", "selection", "muted", "background", "dark_background", "darker_background",
            "lighter_background", "foreground", "dark_foreground", "light_foreground", "bright_foreground",
            "red", "yellow", "green", "cyan", "blue", "magenta", "orange", "brown",
            "bright_red", "bright_yellow", "bright_green", "bright_cyan", "bright_blue", "bright_magenta"]
TEXT = [k for k in REQUIRED if k not in ("mode", "selection", "background", "dark_background",
                                         "darker_background", "lighter_background")]
SURFACES = ["background", "dark_background", "lighter_background", "selection"]

tomls = {}
for p in sorted(root.rglob("*.toml")):
    if ".git" in p.parts:
        continue
    try:
        tomls[p] = tomllib.loads(p.read_text())
    except tomllib.TOMLDecodeError as e:
        err(f"{p.relative_to(root)}: not valid TOML: {e}")


def lum(hexcolor):
    h = hexcolor.lstrip("#")
    def f(v):
        v /= 255
        return v / 12.92 if v <= 0.04045 else ((v + 0.055) / 1.055) ** 2.4
    r, g, b = (f(int(h[i:i + 2], 16)) for i in (0, 2, 4))
    return 0.2126 * r + 0.7152 * g + 0.0722 * b


def contrast(a, b):
    la, lb = sorted((lum(a), lum(b)), reverse=True)
    return (la + 0.05) / (lb + 0.05)


themes = [root, root / "variants/colored-pencils-night"]
for d in themes:
    p = d / "colors.toml"
    c = tomls.get(p)
    rel = p.relative_to(root)
    if c is None:
        err(f"{rel}: missing")
        continue
    for k in REQUIRED:
        if k not in c:
            err(f"{rel}: missing key {k}")
    hexes = {k: v for k, v in c.items() if isinstance(v, str) and re.fullmatch(r"#[0-9a-fA-F]{6}", v)}
    for k in TEXT:
        for s in SURFACES:
            if k in hexes and s in hexes:
                r = contrast(hexes[k], hexes[s])
                if r < 7:
                    err(f"{rel}: {k} {hexes[k]} on {s} {hexes[s]} is {r:.2f}:1 (needs 7:1)")
    if "foreground" in hexes and contrast(hexes["foreground"], hexes["background"]) < 9:
        err(f"{rel}: body text is under 9:1 on the paper")
    palette = {v.lower() for v in hexes.values()}
    for sp in sorted(d.glob("shell.*.toml")):
        for section in tomls.get(sp, {}).values():
            for key, value in section.items():
                if isinstance(value, str) and value.startswith("#") and value.lower() not in palette:
                    # the notification countdown bar uses the raw neon tube color, not a text color
                    if key != "countdown":
                        err(f"{sp.relative_to(root)}: {key} = {value} is not a color of {rel}")
    if d != root:
        mine = {p.name for p in d.glob("shell.*.toml")}
        light = {p.name for p in root.glob("shell.*.toml")}
        if mine != light:
            err(f"{d.relative_to(root)}: shell overrides differ from the light theme's: {sorted(mine ^ light)}")


# ---- Images ---------------------------------------------------------------------
def jpeg_size(p):
    data = p.read_bytes()
    if data[:2] != b"\xff\xd8":
        return None
    i = 2
    while i < len(data):
        while data[i] == 0xFF:
            i += 1
        marker = data[i]
        i += 1
        if marker in (0xD8, 0xD9):
            continue
        length = struct.unpack(">H", data[i:i + 2])[0]
        if 0xC0 <= marker <= 0xCF and marker not in (0xC4, 0xC8, 0xCC):
            h, w = struct.unpack(">HH", data[i + 3:i + 7])
            return w, h
        i += length
    return None


for d in themes:
    bgs = sorted(p for p in (d / "backgrounds").glob("*") if p.is_file())
    stems = {p.stem for p in bgs}
    intros = {p.stem for p in (d / "backgrounds/intros").glob("*.mp4")}
    if stems != intros:
        err(f"{(d / 'backgrounds/intros').relative_to(root)}: every wallpaper needs an intro of the same name (tools/render-intros.py): {', '.join(sorted(stems ^ intros))}")
    if not 2 <= len(bgs) <= 8:
        err(f"{(d / 'backgrounds').relative_to(root)}: {len(bgs)} wallpapers (keep 2 to 8, the same set in both variants)")
    for p in bgs:
        size = jpeg_size(p) if p.suffix.lower() in (".jpg", ".jpeg") else None
        if size != (2560, 1600):
            err(f"{p.relative_to(root)}: {size or 'not a JPEG'} (wallpapers are 2560x1600 so they fill a 16:10 screen)")

names = {d: sorted(p.name for p in (d / "backgrounds").glob("*") if p.is_file()) for d in themes}
if len(set(map(tuple, names.values()))) > 1:
    err("the light and night variants must ship the same wallpapers: " + "; ".join(
        f"{d.relative_to(root) if d != root else '.'}: {', '.join(n)}" for d, n in names.items()))


# ---- READMEs ----------------------------------------------------------------------
readmes = sorted(root.glob("README*.md"))
mentioned = {}
path_re = re.compile(r"\]\((?!https?://|#|mailto:)([^)\s]+)\)|`((?:[\w.-]+/)*[\w.-]+\.(?:sh|toml|qml|py|png|jpg|json|service|md)|(?:[\w.-]+/)+)`")
for p in readmes:
    text = p.read_text()
    for i, block in enumerate(re.findall(r"```json\n(.*?)```", text, re.S)):
        try:
            json.loads(block)
        except json.JSONDecodeError as e:
            err(f"{p.name}: JSON example {i + 1} does not parse: {e}")
    refs = set()
    for m in path_re.finditer(text):
        ref = (m.group(1) or m.group(2)).split("#")[0]
        if ref.startswith(("~", "/", "$")) or not ref:
            continue
        ref = ref.rstrip("/")
        if re.fullmatch(r"README(\.[\w-]+)?\.md", ref):
            continue  # the language switcher
        refs.add(ref)
        # a bare file name (a wallpaper, a script) may live in any folder
        exists = (root / ref).exists() or ("/" not in ref and any(x.name == ref for x in root.rglob(ref) if ".git" not in x.parts))
        if not exists:
            err(f"{p.name}: mentions {ref}, which does not exist")
    mentioned[p.name] = refs
if mentioned:
    base = mentioned.get("README.md", set())
    for name, refs in mentioned.items():
        if refs != base:
            missing, extra = sorted(base - refs), sorted(refs - base)
            err(f"{name}: does not mention the same files as README.md (missing {missing}, extra {extra})")

# ---- Generated files ------------------------------------------------------------------
r = subprocess.run([sys.executable, str(root / "tools/make-extras.py"), "--check"], capture_output=True, text=True)
if r.returncode:
    err(r.stdout.strip() or r.stderr.strip())

if errors:
    print(f"{len(errors)} problem(s):")
    for e in errors:
        print("  -", e)
    sys.exit(1)
print(f"ok: {len(tomls)} TOML files, {len(readmes)} READMEs, contrast and wallpapers checked")
