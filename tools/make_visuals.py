#!/usr/bin/env python3
"""Build a README banner from the rendered 3D gameplay frame."""
from pathlib import Path
from PIL import Image, ImageDraw, ImageFont

ROOT = Path(__file__).resolve().parents[1]
IMG = ROOT / "docs" / "images"
FONT = ROOT / "assets" / "fonts" / "NotoSans-Bold.ttf"


def main():
    src = Image.open(IMG / "gameplay-kingdom.png").convert("RGB")
    w, h = 1600, 620
    src = src.resize((w, h), Image.LANCZOS)
    over = Image.new("RGBA", (w, h), (0, 0, 0, 0))
    d = ImageDraw.Draw(over)
    d.rectangle((0, 0, w, h), fill=(5, 10, 10, 115))
    d.rectangle((56, 50, 66, h - 50), fill=(224, 184, 80))
    f1 = ImageFont.truetype(str(FONT), 110)
    f2 = ImageFont.truetype(str(FONT), 42)
    d.text((96, 80), "MAHARAJ", font=f1, fill=(244, 230, 200))
    d.text((96, 210), "ABSURD BUREAUCRACY", font=f1, fill=(224, 184, 80))
    d.line((100, 350, 800, 350), fill=(224, 184, 80), width=3)
    d.text((104, 380), "3D COMEDY MANAGEMENT  /  15 DECREES  /  BLENDER MODELS",
           font=f2, fill=(120, 220, 200))
    chips = ["90% TAX", "200 CITIZENS", "CONSTITUTION", "FLYING ARROW"]
    f3 = ImageFont.truetype(str(FONT), 26)
    x = 104
    for c in chips:
        tw = d.textbbox((0, 0), c, font=f3)[2]
        d.rounded_rectangle((x, 480, x + tw + 36, 540), radius=8,
                            fill=(8, 20, 20, 220), outline=(224, 184, 80), width=2)
        d.text((x + 18, 510), c, font=f3, fill=(120, 220, 200), anchor="lm")
        x += tw + 52
    d.rectangle((0, h - 8, w, h), fill=(224, 184, 80))
    Image.alpha_composite(src.convert("RGBA"), over).convert("RGB").save(
        IMG / "banner.png", optimize=True)
    print("banner", (IMG / "banner.png").stat().st_size // 1024, "KB")


if __name__ == "__main__":
    main()
