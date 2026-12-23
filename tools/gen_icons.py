#!/usr/bin/env python3
"""Generate procedural toy-style launcher icons for Marina Está de Férias."""
from pathlib import Path
from PIL import Image, ImageDraw

OUT_DIR = Path(__file__).resolve().parent.parent / "assets" / "icons"
OUT_DIR.mkdir(parents=True, exist_ok=True)


def draw_bg(size: int, rounded: bool = False) -> Image.Image:
    # Warm sunlit sky to cozy cream gradient
    img = Image.new("RGBA", (size, size), (255, 243, 220, 255))
    px = img.load()
    for y in range(size):
        t = y / max(1, size - 1)
        if t < 0.62:
            k = t / 0.62
            r = int(124 + (208 - 124) * k)
            g = int(206 + (238 - 206) * k)
            b = int(248 + (252 - 248) * k)
        else:
            k = (t - 0.62) / 0.38
            r = int(155 + (116 - 155) * k)
            g = int(224 + (196 - 224) * k)
            b = int(107 + (84 - 107) * k)
        for x in range(size):
            px[x, y] = (r, g, b, 255)

    draw = ImageDraw.Draw(img, "RGBA")
    # Soft rolling hills & sun glow
    s = size
    draw.ellipse([s * 0.62, s * 0.08, s * 0.90, s * 0.36], fill=(255, 245, 190, 230))
    draw.ellipse([s * 0.66, s * 0.12, s * 0.86, s * 0.32], fill=(255, 226, 112, 255))
    # Fluffy clouds
    for cx, cy, cr in [(0.22, 0.24, 0.09), (0.31, 0.21, 0.11), (0.40, 0.25, 0.08)]:
        draw.ellipse([(cx - cr) * s, (cy - cr * 0.72) * s, (cx + cr) * s, (cy + cr * 0.72) * s], fill=(255, 253, 248, 225))
    # Curved meadow hill
    draw.ellipse([-s * 0.2, s * 0.56, s * 1.2, s * 1.35], fill=(155, 224, 107, 255))
    draw.ellipse([-s * 0.1, s * 0.64, s * 1.1, s * 1.35], fill=(134, 207, 98, 255))

    if rounded:
        mask = Image.new("L", (size, size), 0)
        md = ImageDraw.Draw(mask)
        md.rounded_rectangle([0, 0, size - 1, size - 1], radius=int(size * 0.22), fill=255)
        out = Image.new("RGBA", (size, size), (0, 0, 0, 0))
        out.paste(img, (0, 0), mask)
        return out
    return img


def draw_marina_emblem(img: Image.Image, scale: float = 1.0) -> Image.Image:
    s = img.width
    layer = Image.new("RGBA", (s, s), (0, 0, 0, 0))
    d = ImageDraw.Draw(layer, "RGBA")
    cx, cy = s * 0.5, s * 0.52

    def e(dx, dy, rx, ry, fill, outline=None, width=0):
        x0 = cx + (dx - rx) * s * scale
        y0 = cy + (dy - ry) * s * scale
        x1 = cx + (dx + rx) * s * scale
        y1 = cy + (dy + ry) * s * scale
        d.ellipse([x0, y0, x1, y1], fill=fill, outline=outline, width=max(1, int(width * s * scale)) if outline else 0)

    def poly(pts, fill):
        d.polygon([(cx + x * s * scale, cy + y * s * scale) for x, y in pts], fill=fill)

    # Contact shadow
    e(0.0, 0.34, 0.24, 0.055, (72, 118, 56, 120))
    # Braids behind head
    for side in (-1, 1):
        e(side * 0.21, 0.04, 0.08, 0.09, (107, 58, 38, 255))
        e(side * 0.23, 0.14, 0.072, 0.08, (138, 82, 54, 255))
        # Red ribbons
        e(side * 0.22, -0.02, 0.055, 0.032, (255, 79, 94, 255))
    # Red dress torso
    poly([(-0.12, 0.13), (0.12, 0.13), (0.20, 0.33), (-0.20, 0.33)], (238, 79, 63, 255))
    e(0.0, 0.315, 0.20, 0.045, (201, 58, 44, 255))
    # White collar shirt
    e(0.0, 0.14, 0.11, 0.055, (255, 250, 240, 255))
    # Golden scarf
    e(0.0, 0.115, 0.135, 0.042, (255, 207, 63, 255))
    poly([(0.05, 0.13), (0.13, 0.12), (0.16, 0.25), (0.09, 0.26)], (255, 207, 63, 255))
    # Hair back puff
    e(0.0, -0.09, 0.235, 0.225, (107, 58, 38, 255))
    # Face
    e(0.0, -0.055, 0.195, 0.185, (255, 220, 198, 255))
    # Bangs
    e(-0.11, -0.17, 0.09, 0.065, (107, 58, 38, 255))
    e(0.0, -0.185, 0.105, 0.065, (138, 82, 54, 255))
    e(0.11, -0.165, 0.09, 0.065, (107, 58, 38, 255))
    # Glossy vinyl eyes
    for side in (-1, 1):
        e(side * 0.072, -0.045, 0.028, 0.036, (42, 23, 18, 255))
        e(side * 0.064, -0.058, 0.011, 0.013, (255, 255, 255, 255))
    # Rosy cheeks
    for side in (-1, 1):
        e(side * 0.112, 0.005, 0.04, 0.026, (255, 143, 134, 155))
    # Happy smile arc
    box = [cx - 0.045 * s * scale, cy - 0.01 * s * scale, cx + 0.045 * s * scale, cy + 0.055 * s * scale]
    d.arc(box, start=18, end=162, fill=(138, 62, 52, 255), width=max(2, int(0.016 * s * scale)))
    # Little white kitten Mingau peeking beside Marina with blue collar!
    mx, my = 0.255, 0.23
    e(mx, my, 0.088, 0.08, (255, 252, 245, 255))
    poly([(mx - 0.07, my - 0.03), (mx - 0.06, my - 0.13), (mx - 0.01, my - 0.06)], (255, 252, 245, 255))
    poly([(mx + 0.07, my - 0.03), (mx + 0.06, my - 0.13), (mx + 0.01, my - 0.06)], (255, 252, 245, 255))
    poly([(mx - 0.055, my - 0.04), (mx - 0.05, my - 0.105), (mx - 0.02, my - 0.055)], (255, 180, 190, 255))
    poly([(mx + 0.055, my - 0.04), (mx + 0.05, my - 0.105), (mx + 0.02, my - 0.055)], (255, 180, 190, 255))
    e(mx - 0.03, my - 0.005, 0.014, 0.018, (42, 23, 18, 255))
    e(mx + 0.03, my - 0.005, 0.014, 0.018, (42, 23, 18, 255))
    e(mx, my + 0.018, 0.012, 0.009, (240, 130, 150, 255))
    e(mx, my + 0.068, 0.068, 0.02, (79, 143, 240, 255))
    e(mx, my + 0.082, 0.018, 0.018, (255, 210, 63, 255))

    return Image.alpha_composite(img, layer)


def main():
    main_icon = draw_marina_emblem(draw_bg(512, rounded=True), scale=1.08)
    main_icon.save(OUT_DIR / "icon.png")

    adaptive_bg = draw_bg(432, rounded=False)
    adaptive_bg.save(OUT_DIR / "adaptive_bg.png")

    empty_fg = Image.new("RGBA", (432, 432), (0, 0, 0, 0))
    adaptive_fg = draw_marina_emblem(empty_fg, scale=0.72)
    adaptive_fg.save(OUT_DIR / "adaptive_fg.png")

    print("Generated icons in", OUT_DIR)


if __name__ == "__main__":
    main()
