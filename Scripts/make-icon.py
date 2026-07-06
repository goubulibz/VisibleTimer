#!/usr/bin/env python3
"""Generate VisibleTimer's macOS app icon.

Draws the app's own visual language — a red pie disc "counting down" on a
pure-black rounded square, ringed by subtle tick marks — then emits an
`.iconset` and, if `iconutil` is present, packs it into `AppIcon.icns`.

Run:  python3 Scripts/make-icon.py
Deps: Pillow  (pip install Pillow)
"""
from __future__ import annotations

import math
import shutil
import subprocess
from pathlib import Path

from PIL import Image, ImageDraw

# --- palette (matches the app) -------------------------------------------------
RED = (255, 69, 58)          # #FF453A  the depleting wedge
DISC_BG = (13, 13, 15)       # #0D0D0F  disc well
TICK = (72, 72, 74)          # #48484A  minute ticks
TOP = (28, 28, 30)           # subtle squircle gradient top
BOTTOM = (0, 0, 0)           # squircle gradient bottom

SS = 4                       # supersampling factor for smooth edges
BASE = 1024                  # logical icon size
REMAINING = 0.66             # fraction of the pie still "red" (design pose)


def rounded_mask(size: int, radius: int) -> Image.Image:
    m = Image.new("L", (size, size), 0)
    ImageDraw.Draw(m).rounded_rectangle([0, 0, size - 1, size - 1], radius=radius, fill=255)
    return m


def vertical_gradient(size: int, top: tuple, bottom: tuple) -> Image.Image:
    grad = Image.new("RGB", (1, size))
    for y in range(size):
        t = y / (size - 1)
        grad.putpixel((0, y), tuple(round(top[i] + (bottom[i] - top[i]) * t) for i in range(3)))
    return grad.resize((size, size))


def render(size: int) -> Image.Image:
    """Render one icon at `size` px (supersampled internally)."""
    S = size * SS
    canvas = Image.new("RGBA", (S, S), (0, 0, 0, 0))

    # macOS icon body: inset squircle (~80% of the canvas).
    margin = round(S * 0.098)
    body = S - 2 * margin
    radius = round(body * 0.2237)

    bg = vertical_gradient(body, TOP, BOTTOM).convert("RGBA")
    bg.putalpha(rounded_mask(body, radius))
    canvas.alpha_composite(bg, (margin, margin))

    draw = ImageDraw.Draw(canvas)
    cx = cy = S / 2
    disc_r = body * 0.34

    # minute ticks just outside the disc (12 marks, majors at the quarters)
    for i in range(60):
        if i % 5:
            continue
        major = i % 15 == 0
        ang = math.radians(i / 60 * 360 - 90)
        inner = disc_r + body * 0.020
        outer = disc_r + body * (0.058 if major else 0.040)
        w = max(1, round(body * (0.011 if major else 0.006)))
        draw.line(
            [cx + inner * math.cos(ang), cy + inner * math.sin(ang),
             cx + outer * math.cos(ang), cy + outer * math.sin(ang)],
            fill=TICK, width=w,
        )

    # disc well
    box = [cx - disc_r, cy - disc_r, cx + disc_r, cy + disc_r]
    draw.ellipse(box, fill=DISC_BG)

    # red remaining wedge, from 12 o'clock going clockwise
    start = -90
    end = -90 + REMAINING * 360
    draw.pieslice(box, start=start, end=end, fill=RED)

    return canvas.resize((size, size), Image.LANCZOS)


def main() -> None:
    root = Path(__file__).resolve().parent.parent
    assets = root / "VisibleTimer" / "Assets"
    assets.mkdir(parents=True, exist_ok=True)

    # 1024 master (handy for README / stores)
    render(1024).save(assets / "AppIcon-1024.png")

    iconset = assets / "AppIcon.iconset"
    if iconset.exists():
        shutil.rmtree(iconset)
    iconset.mkdir()

    specs = [
        (16, "icon_16x16.png"), (32, "icon_16x16@2x.png"),
        (32, "icon_32x32.png"), (64, "icon_32x32@2x.png"),
        (128, "icon_128x128.png"), (256, "icon_128x128@2x.png"),
        (256, "icon_256x256.png"), (512, "icon_256x256@2x.png"),
        (512, "icon_512x512.png"), (1024, "icon_512x512@2x.png"),
    ]
    cache: dict[int, Image.Image] = {}
    for px, name in specs:
        cache.setdefault(px, render(px)).save(iconset / name)

    icns = assets / "AppIcon.icns"
    if shutil.which("iconutil"):
        subprocess.run(["iconutil", "-c", "icns", str(iconset), "-o", str(icns)], check=True)
        shutil.rmtree(iconset)
        print(f"Wrote {icns.relative_to(root)}")
    else:
        print(f"iconutil not found; left iconset at {iconset.relative_to(root)}")


if __name__ == "__main__":
    main()
