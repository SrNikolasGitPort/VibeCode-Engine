"""Draws the app icons into icons/. Run from the repository root."""

import os
from PIL import Image, ImageDraw, ImageFont

SIZE = 1024
FONT = "/usr/share/fonts/truetype/google-fonts/Poppins-Bold.ttf"
TOP = (196, 234, 255)
BOTTOM = (104, 180, 230)
NAVY = (20, 38, 58, 255)
WHITE = (255, 255, 255, 255)


def gradient():
    strip = Image.new("RGB", (1, SIZE))
    for y in range(SIZE):
        t = y / (SIZE - 1)
        strip.putpixel((0, y), tuple(round(a + (b - a) * t) for a, b in zip(TOP, BOTTOM)))
    return strip.resize((SIZE, SIZE)).convert("RGBA")


def arrow(draw, cx, cy, scale, turn, fill, width=0):
    points = [(0, -60), (60, 4), (26, 4), (26, 56), (-26, 56), (-26, 4), (-60, 4)]
    cos, sin = ((1, 0), (0, 1), (-1, 0), (0, -1))[turn]
    shape = [(cx + (x * cos - y * sin) * scale, cy + (x * sin + y * cos) * scale) for x, y in points]
    draw.polygon(shape, fill=fill)
    if width:
        draw.line(shape + shape[:2], fill=fill, width=width, joint="curve")


def foreground(scale):
    """The initials over the four lanes: left, down, up and right."""
    layer = Image.new("RGBA", (SIZE, SIZE), (0, 0, 0, 0))
    draw = ImageDraw.Draw(layer)
    font = ImageFont.truetype(FONT, round(390 * scale))
    centre = (512, 512 - 80 * scale)
    draw.text((centre[0], centre[1] + 16 * scale), "VB", font=font, anchor="mm", fill=NAVY,
              stroke_width=round(30 * scale), stroke_fill=NAVY)
    draw.text(centre, "VB", font=font, anchor="mm", fill=WHITE, stroke_width=round(4 * scale), stroke_fill=WHITE)
    for index, turn in enumerate((3, 2, 0, 1)):
        x = 512 + (index - 1.5) * 150 * scale
        y = 512 + 190 * scale
        arrow(draw, x, y, scale, turn, NAVY, width=round(30 * scale))
        arrow(draw, x, y, scale, turn, WHITE)
    return layer


def masked(image, radius):
    mask = Image.new("L", (SIZE * 2, SIZE * 2), 0)
    ImageDraw.Draw(mask).rounded_rectangle((0, 0, SIZE * 2 - 1, SIZE * 2 - 1), radius * 2, fill=255)
    out = image.copy()
    out.putalpha(mask.resize((SIZE, SIZE), Image.LANCZOS))
    return out


def save(image, path, size):
    os.makedirs(os.path.dirname(path), exist_ok=True)
    image.resize((size, size), Image.LANCZOS).save(path)


full = gradient()
full.alpha_composite(foreground(1.3))

rounded = masked(full, 220)
for size in (16, 32, 64):
    save(rounded, f"icons/icon{size}.png", size)
save(rounded, "icons/iconOG.png", 1024)
save(full.convert("RGB"), "icons/ios.png", 1024)

adaptive_front = foreground(0.88)
circle = masked(full, 512)
for density, scale in (("mdpi", 1), ("hdpi", 1.5), ("xhdpi", 2), ("xxhdpi", 3), ("xxxhdpi", 4)):
    folder = f"icons/android/mipmap-{density}"
    save(rounded, f"{folder}/ic_launcher.png", round(48 * scale))
    save(circle, f"{folder}/ic_launcher_round.png", round(48 * scale))
    save(adaptive_front, f"{folder}/ic_launcher_foreground.png", round(108 * scale))
    save(gradient(), f"{folder}/ic_launcher_background.png", round(108 * scale))

xml = """<?xml version="1.0" encoding="utf-8"?>
<adaptive-icon xmlns:android="http://schemas.android.com/apk/res/android">
    <background android:drawable="@mipmap/ic_launcher_background" />
    <foreground android:drawable="@mipmap/ic_launcher_foreground" />
</adaptive-icon>
"""
os.makedirs("icons/android/mipmap-anydpi-v26", exist_ok=True)
for name in ("ic_launcher", "ic_launcher_round"):
    with open(f"icons/android/mipmap-anydpi-v26/{name}.xml", "w") as file:
        file.write(xml)
