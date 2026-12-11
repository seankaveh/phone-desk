#!/usr/bin/env python3
"""Tile images into one labeled JPEG sized for a phone screen.

Usage: contact-sheet.py out.jpg img1 img2 ... [--labels A,B,C] [--cols 2]
Labels default to A, B, C... so the user can answer with one letter. Needs Pillow.
"""
import argparse, math, string
from PIL import Image, ImageDraw, ImageFont

p = argparse.ArgumentParser()
p.add_argument("out"); p.add_argument("images", nargs="+")
p.add_argument("--labels"); p.add_argument("--cols", type=int)
p.add_argument("--width", type=int, default=1170, help="sheet width in px (default fits a phone at 3x)")
a = p.parse_args()

labels = a.labels.split(",") if a.labels else list(string.ascii_uppercase)
n = len(a.images); cols = a.cols or (1 if n == 1 else 2 if n <= 4 else 3)
gap = 16; tile_w = (a.width - gap * (cols + 1)) // cols
tiles = []
for path in a.images:
    im = Image.open(path).convert("RGB")
    im = im.resize((tile_w, round(im.height * tile_w / im.width)))
    tiles.append(im)
rows = math.ceil(n / cols)
row_h = [max(t.height for t in tiles[r * cols:(r + 1) * cols]) for r in range(rows)]
sheet = Image.new("RGB", (a.width, sum(row_h) + gap * (rows + 1)), (245, 245, 245))
try:
    font = ImageFont.truetype("Arial Bold.ttf", 44)
except OSError:
    font = ImageFont.load_default(size=44)
d = ImageDraw.Draw(sheet)
y = gap
for r in range(rows):
    x = gap
    for i, t in enumerate(tiles[r * cols:(r + 1) * cols]):
        sheet.paste(t, (x, y))
        label = labels[r * cols + i] if r * cols + i < len(labels) else str(r * cols + i + 1)
        box = d.textbbox((0, 0), label, font=font)
        w, h = box[2] - box[0] + 28, box[3] - box[1] + 20
        d.rounded_rectangle([x + 12, y + 12, x + 12 + w, y + 12 + h], radius=12, fill=(20, 20, 20))
        d.text((x + 12 + w / 2, y + 12 + h / 2), label, font=font, fill="white", anchor="mm")
        x += tile_w + gap
    y += row_h[r] + gap
sheet.save(a.out, quality=85, optimize=True)
print(a.out)
