"""Generates the Android launcher icons for قیمت‌یار.

    python3 tools/make_app_icon.py

Writes, under android/app/src/main/res:
  mipmap-*/ic_launcher.png             legacy icon (Android < 8)
  mipmap-*/ic_launcher_foreground.png  adaptive icon foreground
  drawable/ic_launcher_background.xml  adaptive icon background (blue gradient)
  mipmap-anydpi-v26/ic_launcher.xml    adaptive icon definition
"""
from pathlib import Path
from PIL import Image, ImageDraw, ImageFilter

RES = Path(__file__).resolve().parent.parent / "android/app/src/main/res"
DEEP, BRAND = (10, 36, 114), (31, 107, 255)
S = 1024  # master canvas


def tag_layer(size, scale):
    """A white price tag with a hole, pointing to the upper left."""
    k = 4
    big = size * k
    u = big * scale / 100  # one design unit in pixels
    cx = cy = big / 2

    def p(x, y):  # design coords (tag centre = 0,0) -> pixels
        return (cx + x * u, cy + y * u)

    # Horizontal tag with the pointed end on the left, shrunk by the corner
    # radius r; the thick round-joined outline then restores the full size
    # and rounds every corner.
    r = 5 * u
    pts = [p(-44, 0), p(-20, -25), p(41, -25), p(41, 25), p(-20, 25)]
    mask = Image.new("L", (big, big), 0)
    md = ImageDraw.Draw(mask)
    md.polygon(pts, fill=255)
    md.line(pts + [pts[0]], fill=255, width=int(2 * r), joint="curve")
    for x, y in pts:  # round every corner
        md.ellipse([x - r, y - r, x + r, y + r], fill=255)
    hr = 6 * u
    hx, hy = p(-16, 0)
    md.ellipse([hx - hr, hy - hr, hx + hr, hy + hr], fill=0)

    out = Image.new("RGBA", (big, big), (0, 0, 0, 0))
    out.paste(Image.new("RGBA", (big, big), (255, 255, 255, 255)), (0, 0), mask)
    out = out.rotate(-45, resample=Image.BICUBIC, center=(cx, cy))
    return out.resize((size, size), Image.LANCZOS)


def with_shadow(layer):
    alpha = layer.split()[3]
    sh = Image.new("RGBA", layer.size, (6, 22, 80, 0))
    sh.putalpha(alpha.point(lambda a: int(a * 0.38)))
    sh = sh.filter(ImageFilter.GaussianBlur(layer.width * 0.012))
    off = Image.new("RGBA", layer.size, (0, 0, 0, 0))
    off.paste(sh, (int(layer.width * 0.008), int(layer.width * 0.018)), sh)
    return Image.alpha_composite(off, layer)


def gradient(size):
    g = Image.new("RGB", (size, size))
    px = g.load()
    for y in range(size):
        for x in range(size):
            t = (x + y) / (2 * (size - 1))
            px[x, y] = tuple(int(DEEP[i] + (BRAND[i] - DEEP[i]) * t) for i in range(3))
    return g


def rounded(img, radius):
    m = Image.new("L", img.size, 0)
    ImageDraw.Draw(m).rounded_rectangle([0, 0, img.width - 1, img.height - 1], radius, fill=255)
    out = img.convert("RGBA")
    out.putalpha(m)
    return out


foreground_master = with_shadow(tag_layer(S, 0.46))  # inside the 66% safe zone
legacy_master = Image.alpha_composite(
    rounded(gradient(S), int(S * 0.22)).convert("RGBA"),
    with_shadow(tag_layer(S, 0.62)),
)

for name, px in [("mdpi", 48), ("hdpi", 72), ("xhdpi", 96), ("xxhdpi", 144), ("xxxhdpi", 192)]:
    d = RES / f"mipmap-{name}"
    d.mkdir(parents=True, exist_ok=True)
    legacy_master.resize((px, px), Image.LANCZOS).save(d / "ic_launcher.png")
    fg = int(px * 108 / 48)
    foreground_master.resize((fg, fg), Image.LANCZOS).save(d / "ic_launcher_foreground.png")

(RES / "drawable").mkdir(exist_ok=True)
(RES / "drawable/ic_launcher_background.xml").write_text(
    """<?xml version="1.0" encoding="utf-8"?>
<shape xmlns:android="http://schemas.android.com/apk/res/android" android:shape="rectangle">
    <gradient
        android:angle="315"
        android:startColor="#FF0A2472"
        android:endColor="#FF1F6BFF" />
</shape>
""")
(RES / "mipmap-anydpi-v26").mkdir(exist_ok=True)
(RES / "mipmap-anydpi-v26/ic_launcher.xml").write_text(
    """<?xml version="1.0" encoding="utf-8"?>
<adaptive-icon xmlns:android="http://schemas.android.com/apk/res/android">
    <background android:drawable="@drawable/ic_launcher_background" />
    <foreground android:drawable="@mipmap/ic_launcher_foreground" />
</adaptive-icon>
""")
legacy_master.resize((512, 512), Image.LANCZOS).save(Path("/tmp/claude-0/-home-claude/3c840613-5c4e-5dcf-a287-6a3eb8d736db/scratchpad/icon_preview.png"))
print("done")
