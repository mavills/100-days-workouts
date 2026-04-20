#!/usr/bin/env python3
# /// script
# requires-python = ">=3.11"
# dependencies = ["Pillow>=11"]
# ///
"""Generate app icons in the 11Ups paper-and-ink style.

Renders text on a warm cream paper background with a dot-grid pattern,
matching the app's notebook aesthetic. Outputs icons at all required
Android mipmap densities.

Usage:
    uv run scripts/generate_icon.py
    uv run scripts/generate_icon.py --text "11" --weight 700
    uv run scripts/generate_icon.py --font scripts/fonts/OtherFont.ttf
"""

import argparse
from pathlib import Path

from PIL import Image, ImageDraw, ImageFont

SCRIPT_DIR = Path(__file__).parent

# ---------- palette (mirrors lib/ui/theme/paper_theme.dart) ----------
PAPER = (0xF4, 0xEC, 0xDC)
PAPER_DEEP = (0xEB, 0xE1, 0xCD)
INK = (0x3B, 0x2A, 0x1C)
RULE_DOT = (0x5A, 0x41, 0x28, 22)

# ---------- Android launcher-icon sizes ----------
ANDROID_MIPMAP = {
    "mipmap-mdpi": 48,
    "mipmap-hdpi": 72,
    "mipmap-xhdpi": 96,
    "mipmap-xxhdpi": 144,
    "mipmap-xxxhdpi": 192,
}

DEFAULT_FONT = SCRIPT_DIR / "fonts" / "Caveat-Variable.ttf"
DEFAULT_RES = SCRIPT_DIR.parent / "android" / "app" / "src" / "main" / "res"


def render_icon(
    text: str,
    font_path: Path,
    size: int = 1024,
    weight: int = 700,
    text_scale: float = 0.52,
    y_nudge: float = 0.02,
) -> Image.Image:
    """Render a single icon at *size* × *size* pixels."""
    img = Image.new("RGBA", (size, size), PAPER)
    draw = ImageDraw.Draw(img)

    # --- subtle radial-ish gradient (centre → edges darken slightly) ---
    for ring in range(size // 2, 0, -4):
        t = 1 - ring / (size / 2)
        r = int(PAPER[0] + (PAPER_DEEP[0] - PAPER[0]) * t)
        g = int(PAPER[1] + (PAPER_DEEP[1] - PAPER[1]) * t)
        b = int(PAPER[2] + (PAPER_DEEP[2] - PAPER[2]) * t)
        draw.ellipse(
            [size // 2 - ring, size // 2 - ring, size // 2 + ring, size // 2 + ring],
            fill=(r, g, b),
        )

    # --- dot grid ---
    spacing = size * 18 / 412
    radius = max(0.6, size * 0.9 / 412)
    for y_i in range(int(size / spacing) + 1):
        y = 6 * size / 412 + y_i * spacing
        for x_i in range(int(size / spacing) + 1):
            x = x_i * spacing
            draw.ellipse(
                [x - radius, y - radius, x + radius, y + radius],
                fill=RULE_DOT,
            )

    # --- text ---
    font_size = int(size * text_scale)
    font = ImageFont.truetype(str(font_path), font_size)
    try:
        font.set_variation_by_axes([float(weight)])
    except Exception:
        pass  # non-variable font, use as-is

    bbox = draw.textbbox((0, 0), text, font=font)
    tw, th = bbox[2] - bbox[0], bbox[3] - bbox[1]
    x = (size - tw) / 2 - bbox[0]
    y = (size - th) / 2 - bbox[1] + size * y_nudge
    draw.text((x, y), text, font=font, fill=INK)

    return img


def main() -> None:
    ap = argparse.ArgumentParser(description="Generate 11Ups-style app icons")
    ap.add_argument("--text", default="11", help="Text to render (default: 11)")
    ap.add_argument(
        "--font", type=Path, default=DEFAULT_FONT, help="Path to TTF font file"
    )
    ap.add_argument("--weight", type=int, default=700, help="Variable-font weight axis (default: 700)")
    ap.add_argument(
        "--text-scale", type=float, default=0.52, help="Text size as fraction of icon (default: 0.52)"
    )
    ap.add_argument(
        "--y-nudge", type=float, default=0.02, help="Vertical offset as fraction of icon (default: 0.02)"
    )
    ap.add_argument("--res-dir", type=Path, default=DEFAULT_RES, help="Android res/ directory")
    ap.add_argument("--render-size", type=int, default=1024, help="Internal render size in px")
    args = ap.parse_args()

    if not args.font.exists():
        raise SystemExit(
            f"Font not found: {args.font}\n"
            "Download Caveat with:\n"
            "  curl -fsSL -o scripts/fonts/Caveat-Variable.ttf "
            "'https://github.com/google/fonts/raw/main/ofl/caveat/Caveat%5Bwght%5D.ttf'"
        )

    icon = render_icon(
        args.text,
        args.font,
        size=args.render_size,
        weight=args.weight,
        text_scale=args.text_scale,
        y_nudge=args.y_nudge,
    )

    # high-res reference copy
    hi_res = SCRIPT_DIR / "icon_1024.png"
    icon.save(hi_res)
    print(f"  {hi_res}")

    # Android mipmap icons
    for folder, px in ANDROID_MIPMAP.items():
        out_dir = args.res_dir / folder
        out_dir.mkdir(parents=True, exist_ok=True)
        resized = icon.resize((px, px), Image.LANCZOS)
        out = out_dir / "ic_launcher.png"
        resized.save(out)
        print(f"  {out}  ({px}×{px})")

    print("Done ✓")


if __name__ == "__main__":
    main()
