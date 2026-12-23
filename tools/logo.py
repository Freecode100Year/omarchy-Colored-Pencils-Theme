#!/usr/bin/env python3
"""Omarchy's square logo, the center of the startup and shutdown animations.

  tools/logo.py     write shutdown/plugin/logo.png, the shader's distance field

The grid, size and shading are those of omarchy-theme-set-splash-icon, which
renders the logo Omarchy shows in the middle of the screen while shutting down.
"""
import colorsys
from pathlib import Path
import numpy as np

MASK = """\
###############
#......#......#
#.######...##.#
#.#.........#.#
#.#.........#.#
#.#.........#.#
#.#.........#.#
###.........#.#
#.#.........#.#
#.#.........#.#
#.#.........#.#
#.#.........#.#
#.###########.#
#......#......#
########.######""".split("\n")
CELLS, BLOCK = 15, 12                      # 15x15 blocks of 12 px: 180 px
BAND = (0, 0, 0, 0, 1, 1, 2, 2, 2, 3, 3, 4, 4, 4, 4)
GRID = np.array([[c == "#" for c in row] for row in MASK])
REACH = 4                                  # the field covers this many blocks either way


def bands(accent):
    """The five shades of the logo, 0..255, from the theme's accent."""
    r, g, b = (int(accent.lstrip("#")[i:i + 2], 16) / 255 for i in (0, 2, 4))
    h, l, s = colorsys.rgb_to_hls(r, g, b)
    mid = max(.45, min(.72, l))
    ls = (min(.92, mid + (1 - mid) * .62), min(.84, mid + (1 - mid) * .30), mid, max(.28, mid * .66), max(.18, mid * .38))
    return np.array([colorsys.hls_to_rgb(h, x, s * k) for x, k in zip(ls, (1, 1, 1, .65, .5))], np.float32) * 255


def field(per_block, blocks=30):
    """Signed distance to the logo's edge in blocks, negative inside, on a
    square `blocks` wide with the logo in the middle."""
    n = per_block * blocks
    c = (np.arange(n, dtype=np.float32) + .5) / per_block - blocks / 2 + CELLS / 2
    y, x = np.meshgrid(c, c, indexing="ij")

    def to(cells):
        d = np.full((n, n), 1e9, np.float32)
        for r, k in np.argwhere(cells):
            dx, dy = np.maximum(np.abs(x - k - .5) - .5, 0), np.maximum(np.abs(y - r - .5) - .5, 0)
            d = np.minimum(d, np.hypot(dx, dy))
        return d
    empty = np.pad(~GRID, 1, constant_values=True)
    x, y = x + 1, y + 1
    inside = to(empty)
    x, y = x - 1, y - 1
    outside = to(GRID)
    return np.where(outside > 0, outside, -inside)


if __name__ == "__main__":
    from PIL import Image
    out = Path(__file__).resolve().parent.parent / "shutdown/plugin/logo.png"
    d = np.clip(field(8) / REACH * .5 + .5, 0, 1)
    Image.fromarray(np.round(d * 255).astype(np.uint8)).convert("RGB").save(out, optimize=True)
    print(out)
