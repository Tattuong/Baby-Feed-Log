"""Generate BabyNest square app logo (1024x1024, sharp corners)."""
from __future__ import annotations

import math
from pathlib import Path

from PIL import Image, ImageDraw, ImageFilter

SIZE = 1024
OUT = Path(__file__).resolve().parents[1] / "assets" / "logo.png"

ROSE_DEEP = (157, 23, 77)
ROSE = (255, 107, 157)
ROSE_LIGHT = (255, 143, 179)
LAVENDER = (129, 140, 248)
MINT = (94, 234, 212)
GOLD = (251, 191, 36)
WHITE = (255, 255, 255)
CREAM = (255, 248, 251)


def lerp(a: int, b: int, t: float) -> int:
    return int(a + (b - a) * t)


def square_gradient(size: int) -> Image.Image:
    img = Image.new("RGB", (size, size))
    px = img.load()
    for y in range(size):
        for x in range(size):
            t = x / size * 0.4 + y / size * 0.6
            r = lerp(ROSE_DEEP[0], ROSE[0], t * 0.85)
            g = lerp(ROSE_DEEP[1], ROSE_LIGHT[1], t * 0.7)
            b = lerp(ROSE_DEEP[2], LAVENDER[2], t * 0.5)
            px[x, y] = (r, g, b)
    return img


def draw_nest(draw: ImageDraw.ImageDraw) -> None:
    # Nest bowl — square-corner aesthetic base
    draw.polygon(
        [(220, 620), (804, 620), (760, 740), (264, 740)],
        fill=(139, 90, 43, 220),
    )
    draw.polygon(
        [(240, 600), (784, 600), (740, 680), (284, 680)],
        fill=(180, 120, 60, 240),
    )
    # Nest rim lines
    for i in range(6):
        y = 590 + i * 14
        draw.line([(260 + i * 8, y), (764 - i * 8, y)], fill=(210, 150, 80, 180), width=6)


def draw_baby(draw: ImageDraw.ImageDraw) -> None:
    # Head
    draw.ellipse((412, 280, 612, 480), fill=CREAM + (255,))
    draw.ellipse((412, 280, 612, 480), outline=WHITE + (120,), width=6)
    # Hair tuft
    draw.ellipse((460, 250, 564, 310), fill=ROSE_DEEP + (200,))
    # Eyes (closed sleeping)
    draw.arc((450, 360, 490, 390), start=0, end=180, fill=ROSE_DEEP + (180,), width=5)
    draw.arc((534, 360, 574, 390), start=0, end=180, fill=ROSE_DEEP + (180,), width=5)
    # Cheeks
    draw.ellipse((430, 410, 470, 450), fill=ROSE + (100,))
    draw.ellipse((554, 410, 594, 450), fill=ROSE + (100,))
    # Body swaddle
    draw.rectangle((380, 470, 644, 620), fill=WHITE + (250,))
    draw.rectangle((380, 470, 644, 620), outline=LAVENDER + (150,), width=6)
    # Swaddle fold lines
    draw.line([(512, 470), (512, 620)], fill=LAVENDER + (80,), width=3)


def draw_star(draw: ImageDraw.ImageDraw) -> None:
    cx, cy = 780, 300
    points = []
    for i in range(5):
        angle = math.radians(-90 + i * 72)
        points.append((cx + 36 * math.cos(angle), cy + 36 * math.sin(angle)))
        angle2 = math.radians(-90 + i * 72 + 36)
        points.append((cx + 16 * math.cos(angle2), cy + 16 * math.sin(angle2)))
    draw.polygon(points, fill=GOLD + (255,))
    draw.polygon(points, outline=WHITE + (180,), width=3)


def draw_heart(draw: ImageDraw.ImageDraw) -> None:
    cx, cy = 260, 320
    draw.ellipse((cx - 28, cy - 28, cx, cy + 4), fill=MINT + (220,))
    draw.ellipse((cx, cy - 28, cx + 28, cy + 4), fill=MINT + (220,))
    draw.polygon([(cx - 30, cy - 4), (cx + 30, cy - 4), (cx, cy + 36)], fill=MINT + (220,))


def main() -> None:
    base = square_gradient(SIZE).convert("RGBA")
    overlay = Image.new("RGBA", (SIZE, SIZE), (0, 0, 0, 0))
    draw = ImageDraw.Draw(overlay)
    draw_nest(draw)
    draw_baby(draw)
    draw_star(draw)
    draw_heart(draw)

    glow = Image.new("RGBA", (SIZE, SIZE), (0, 0, 0, 0))
    glow_draw = ImageDraw.Draw(glow)
    glow_draw.ellipse((360, 240, 664, 540), fill=(255, 255, 255, 35))
    glow = glow.filter(ImageFilter.GaussianBlur(45))

    composed = Image.alpha_composite(base, glow)
    composed = Image.alpha_composite(composed, overlay)
    OUT.parent.mkdir(parents=True, exist_ok=True)
    composed.convert("RGB").save(OUT, format="PNG", optimize=True)
    print(f"Saved BabyNest logo: {OUT} ({SIZE}x{SIZE})")


if __name__ == "__main__":
    main()
