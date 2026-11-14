#!/usr/bin/env python3
"""Turn a photo into a category-card photo: blue duotone, transparent,
fading out towards the text side of the card.

    python3 tools/make_category_photo.py photo.jpg cars
    -> assets/images/categories/cars.webp

    python3 tools/make_category_photo.py --all my_photos/
    -> every file named after a category (currency, cars, mobile, laptop,
       appliances, gadgets, food; any image extension)

Product shots on a white background are cut out automatically; ordinary
photos (a car on a street, ...) are blended in like a "screen" layer, so
dark areas turn transparent and the card gradient shows through.
Needs Pillow and numpy.
"""
import sys
from pathlib import Path

import numpy as np
from PIL import Image, ImageDraw, ImageFilter

W, H = 720, 440
DARK = np.array([8, 28, 96], dtype=np.float32)
LIGHT = np.array([205, 224, 255], dtype=np.float32)


def smoothstep(a, b, x):
    t = np.clip((x - a) / (b - a), 0, 1)
    return t * t * (3 - 2 * t)


def is_product(im):
    a = np.asarray(im.convert("RGB"), dtype=np.float32)
    edge = np.concatenate([a[:4].reshape(-1, 3), a[-4:].reshape(-1, 3),
                           a[:, :4].reshape(-1, 3), a[:, -4:].reshape(-1, 3)])
    return edge.min(axis=1).mean() > 235


def cutout_alpha(im):
    """1 = product, 0 = white background connected to the border."""
    small = im.convert("RGB").resize((600, 600), Image.LANCZOS)
    a = np.asarray(small)
    near_white = (a.min(axis=2) >= 244).astype(np.uint8) * 255
    mask = Image.fromarray(near_white).copy()  # writable copy for floodfill
    for seed in [(0, 0), (599, 0), (0, 599), (599, 599)]:
        if mask.getpixel(seed) == 255:
            ImageDraw.floodfill(mask, seed, 128, thresh=0)
    bg = np.asarray(mask) == 128
    alpha = Image.fromarray(((~bg) * 255).astype(np.uint8))
    alpha = alpha.filter(ImageFilter.GaussianBlur(1.2)).resize(im.size, Image.LANCZOS)
    return alpha


def duotone(gray):
    g = np.clip(gray, 0, 1)[..., None]
    return DARK + (LIGHT - DARK) * g


def build(src, out):
    im = Image.open(src).convert("RGB")
    product = is_product(im)
    if product:
        alpha_img = cutout_alpha(im)
        box = alpha_img.point(lambda v: 255 if v > 40 else 0).getbbox()
        im, alpha_img = im.crop(box), alpha_img.crop(box)
        scale = min((W * 0.74) / im.width, (H * 0.96) / im.height)
        size = (round(im.width * scale), round(im.height * scale))
        im, alpha_img = im.resize(size, Image.LANCZOS), alpha_img.resize(size, Image.LANCZOS)
        canvas = Image.new("RGB", (W, H), (255, 255, 255))
        acanvas = Image.new("L", (W, H), 0)
        pos = (int(W * 0.03), (H - size[1]) // 2)
        canvas.paste(im, pos)
        acanvas.paste(alpha_img, pos)
        im, alpha = canvas, np.asarray(acanvas, dtype=np.float32) / 255
    else:
        s = max(W / im.width, H / im.height)
        im = im.resize((round(im.width * s), round(im.height * s)), Image.LANCZOS)
        l, t = (im.width - W) // 2, (im.height - H) // 2
        im = im.crop((l, t, l + W, t + H))
        alpha = None

    gray = np.asarray(im.convert("L"), dtype=np.float32) / 255
    if product:
        rgb = duotone(0.15 + 0.85 * gray)
    else:
        gray = np.clip((gray - 0.12) / 0.8, 0, 1)
        rgb = duotone(0.35 + 0.65 * gray)
        alpha = gray ** 1.15

    yy, xx = np.mgrid[0:H, 0:W].astype(np.float32)
    x, y = xx / (W - 1), yy / (H - 1)
    fade = 1 - smoothstep(0.40, 1.0, x)  # photo on the left, text on the right
    if not product:
        fade *= smoothstep(0.0, 0.18, y) * (1 - smoothstep(0.82, 1.0, y))
        fade *= smoothstep(0.0, 0.10, x)
    alpha = np.clip(alpha * fade * 0.95, 0, 1)

    rgba = np.dstack([rgb, alpha * 255]).astype(np.uint8)
    Image.fromarray(rgba, "RGBA").save(out, "WEBP", quality=86, method=6)
    return "product" if product else "photo"


NAMES = ["currency", "cars", "mobile", "laptop",
         "appliances", "gadgets", "food"]

if __name__ == "__main__":
    dest = Path(__file__).resolve().parent.parent / "assets/images/categories"
    dest.mkdir(parents=True, exist_ok=True)
    if len(sys.argv) == 3 and sys.argv[1] == "--all":
        folder = Path(sys.argv[2])
        for f in sorted(folder.iterdir()):
            if f.stem in NAMES and f.suffix.lower() in {".jpg", ".jpeg", ".png", ".webp"}:
                out = dest / f"{f.stem}.webp"
                print(f.name, build(f, out), "->", out)
    elif len(sys.argv) == 3:
        out = dest / f"{sys.argv[2]}.webp"
        print(build(sys.argv[1], out), "->", out)
    else:
        sys.exit(__doc__)
