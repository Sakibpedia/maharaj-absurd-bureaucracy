#!/usr/bin/env python3
"""Create CrazyGames cover images from the rendered 3D gameplay frame."""
from pathlib import Path
from PIL import Image, ImageDraw, ImageFont

ROOT = Path(__file__).resolve().parents[1]
IMG = ROOT / "docs" / "images"
OUT = IMG / "covers"
OUT.mkdir(parents=True, exist_ok=True)
FONT = ROOT / "assets" / "fonts" / "NotoSans-Bold.ttf"
SRC = Image.open(IMG / "gameplay-kingdom.png").convert("RGB")


def cover(size, name):
    w, h = size
    sw, sh = SRC.size
    scale = max(w / sw, h / sh)
    im = SRC.resize((int(sw * scale), int(sh * scale)), Image.LANCZOS)
    x = (im.width - w) // 2
    y = (im.height - h) // 2
    im = im.crop((x, y, x + w, y + h))
    over = Image.new("RGBA", (w, h), (0, 0, 0, 0))
    d = ImageDraw.Draw(over)
    d.rectangle((0, h - int(h * 0.22), w, h), fill=(6, 12, 12, 200))
    fs = int(w * 0.055)
    f = ImageFont.truetype(str(FONT), fs)
    d.text((int(w * 0.04), h - int(h * 0.19)), "MAHARAJ", font=f, fill=(244, 226, 190))
    d.text((int(w * 0.04), h - int(h * 0.10)), "ABSURD BUREAUCRACY", font=f, fill=(226, 184, 80))
    Image.alpha_composite(im.convert("RGBA"), over).convert("RGB").save(OUT / name, optimize=True)
    print(name, (OUT / name).stat().st_size // 1024, "KB")


if __name__ == "__main__":
    cover((1920, 1080), "cover-landscape.png")
    cover((800, 1200), "cover-portrait.png")
    cover((800, 800), "cover-square.png")
