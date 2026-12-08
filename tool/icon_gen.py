"""Launcher icon generator (DNT-33).

One geometry source for every icon output, so the vector drawables, the
legacy PNG mipmaps and the design previews never drift apart:

  * android/app/src/main/res/drawable/ic_launcher_foreground.xml  (chosen variant)
  * android/app/src/main/res/drawable/ic_launcher_monochrome.xml  (themed icon, Android 13+)
  * android/app/src/main/res/mipmap-*dpi/ic_launcher(_round).png  (legacy)
  * docs/design/icon/variant_<x>_foreground.xml                   (every variant, to swap later)
  * docs/design/icon/variant_<x>_512.png, variant_<x>_masks.png, variants.png

The mark is drawn in the 108 x 108 adaptive-icon viewport and stays inside
the 66 dp safe circle (radius 33 around the centre, stroke included).
Only stroked paths with round caps and joins: no gradient, shadow or glow.

Usage (from the project folder): python tool/icon_gen.py [--variant a|b|c]
Needs Pillow (image previews only; the app itself gets no new package).
"""

from __future__ import annotations

import argparse
import math
from dataclasses import dataclass, field
from pathlib import Path

from PIL import Image, ImageDraw, ImageFont

ROOT = Path(__file__).resolve().parent.parent
RES = ROOT / "android" / "app" / "src" / "main" / "res"
DOCS = ROOT / "docs" / "design" / "icon"

BACKGROUND = (0, 0, 0)  # AMOLED black
MARK = (0xD9, 0xB4, 0x4A)  # matte yellow
MARK_HEX = "#FFD9B44A"
SAFE_RADIUS = 33.0  # 66 / 2 dp
CENTRE = 54.0


# --------------------------------------------------------------------------
# Geometry: a stroke is a list of segments; each segment knows its XML path
# command and how to flatten itself into points for the raster previews.
# --------------------------------------------------------------------------


@dataclass
class Stroke:
    width: float
    start: tuple[float, float]
    commands: list[str] = field(default_factory=list)
    points: list[tuple[float, float]] = field(default_factory=list)

    def __post_init__(self) -> None:
        self.points = [self.start]
        self.commands = [f"M{_f(self.start[0])},{_f(self.start[1])}"]

    def line(self, x: float, y: float) -> "Stroke":
        self.commands.append(f"L{_f(x)},{_f(y)}")
        self.points.append((x, y))
        return self

    def quad(self, cx: float, cy: float, x: float, y: float) -> "Stroke":
        self.commands.append(f"Q{_f(cx)},{_f(cy)} {_f(x)},{_f(y)}")
        x0, y0 = self.points[-1]
        for i in range(1, 25):
            t = i / 24
            u = 1 - t
            self.points.append(
                (
                    u * u * x0 + 2 * u * t * cx + t * t * x,
                    u * u * y0 + 2 * u * t * cy + t * t * y,
                )
            )
        return self

    def arc(self, cx: float, cy: float, r: float, a0: float, a1: float) -> "Stroke":
        """Clockwise (screen) arc from angle a0 to a1, degrees, a1 > a0.

        The stroke must already stand at the a0 point.
        """
        end = _polar(cx, cy, r, a1)
        large = 1 if (a1 - a0) > 180 else 0
        self.commands.append(f"A{_f(r)},{_f(r)} 0 {large},1 {_f(end[0])},{_f(end[1])}")
        steps = max(8, int((a1 - a0) / 3))
        for i in range(1, steps + 1):
            self.points.append(_polar(cx, cy, r, a0 + (a1 - a0) * i / steps))
        return self

    def path_data(self) -> str:
        return " ".join(self.commands)


def _f(v: float) -> str:
    text = f"{v:.2f}".rstrip("0").rstrip(".")
    return text if text not in ("-0", "") else "0"


def _polar(cx: float, cy: float, r: float, deg: float) -> tuple[float, float]:
    rad = math.radians(deg)
    return (cx + r * math.cos(rad), cy + r * math.sin(rad))


def _fit(strokes: list[Stroke], reach: float) -> list[Stroke]:
    """Centres the strokes' bounding box and scales the geometry (not the
    stroke widths) so the outermost stroke edge sits [reach] dp from the
    centre: every variant gets the same optical size."""
    xs = [p[0] for s in strokes for p in s.points]
    ys = [p[1] for s in strokes for p in s.points]
    cx, cy = (min(xs) + max(xs)) / 2, (min(ys) + max(ys)) / 2
    far = max(
        math.hypot(x - cx, y - cy) + s.width / 2 for s in strokes for x, y in s.points
    )
    widest = max(s.width for s in strokes) / 2
    k = (reach - widest) / (far - widest)

    def move(x: float, y: float) -> tuple[float, float]:
        return (CENTRE + (x - cx) * k, CENTRE + (y - cy) * k)

    out = []
    for s in strokes:
        moved = Stroke(s.width, move(*s.start))
        moved.commands = [_move_command(c, move, k) for c in s.commands]
        moved.points = [move(x, y) for x, y in s.points]
        out.append(moved)
    return out


def _move_command(cmd: str, move, k: float) -> str:
    kind, rest = cmd[0], cmd[1:]
    if kind == "A":
        rx_ry, flags_a, flags_b, end = rest.split(" ")
        rx, ry = (float(v) * k for v in rx_ry.split(","))
        x, y = move(*(float(v) for v in end.split(",")))
        return f"A{_f(rx)},{_f(ry)} {flags_a} {flags_b} {_f(x)},{_f(y)}"
    pairs = []
    for pair in rest.split(" "):
        x, y = move(*(float(v) for v in pair.split(",")))
        pairs.append(f"{_f(x)},{_f(y)}")
    return kind + " ".join(pairs)


REACH = 24.0  # outermost stroke edge, dp from the centre (safe zone 33)


W = 8.0  # bold stroke: about 5 dp on a 48 dp icon


def variant_a() -> list[Stroke]:
    """A: the tick's rising arm bends into a forward-flowing line."""
    corner = (62.0, 44.0)
    bend = 9.0
    back = (corner[0] - bend / math.sqrt(2), corner[1] + bend / math.sqrt(2))
    s = Stroke(W, (30.0, 53.0)).line(41.0, 64.0).line(*back)
    s.quad(corner[0], corner[1], corner[0] + bend, corner[1]).line(81.0, 44.0)
    return _fit([s], REACH)


def variant_b() -> list[Stroke]:
    """B: a ring that runs forward into an arrowhead, with a tick inside."""
    r = 21.0
    a0, a1 = -20.0, 270.0 + 5.0
    ring = Stroke(6.5, _polar(CENTRE, CENTRE, r, a0)).arc(CENTRE, CENTRE, r, a0, a1)
    tip = _polar(CENTRE, CENTRE, r, a1)
    # Tangent of a clockwise arc at a1, then a chevron behind the tip.
    t = math.radians(a1)
    dirx, diry = -math.sin(t), math.cos(t)
    arm = 8.0
    bx, by = -dirx, -diry  # back along the ring, turned +-45 degrees
    k = math.sqrt(0.5)
    left = (tip[0] + arm * k * (bx - by), tip[1] + arm * k * (bx + by))
    right = (tip[0] + arm * k * (bx + by), tip[1] + arm * k * (by - bx))
    head = Stroke(6.5, left).line(*tip).line(*right)
    tick = Stroke(6.5, (45.0, 55.0)).line(51.0, 61.0).line(63.0, 49.0)
    return _fit([ring, head, tick], REACH)


def variant_c() -> list[Stroke]:
    """C (implementer's proposal): a tick whose rising arm is an arrow."""
    tip = (74.0, 39.0)
    s = Stroke(W, (30.0, 56.0)).line(43.0, 69.0).line(*tip)
    head = Stroke(W, (tip[0] - 14.0, tip[1])).line(*tip).line(tip[0], tip[1] + 14.0)
    return _fit([s, head], REACH)


VARIANTS = {"a": variant_a, "b": variant_b, "c": variant_c}


def check_safe_zone(name: str, strokes: list[Stroke]) -> float:
    worst = 0.0
    for s in strokes:
        for x, y in s.points:
            worst = max(worst, math.hypot(x - CENTRE, y - CENTRE) + s.width / 2)
    if worst > SAFE_RADIUS:
        raise SystemExit(f"variant {name}: reaches {worst:.1f} dp, outside the safe zone")
    return worst


# --------------------------------------------------------------------------
# Outputs
# --------------------------------------------------------------------------


def vector_xml(strokes: list[Stroke], color: str, comment: str) -> str:
    paths = "\n".join(
        f"""    <path
        android:strokeColor="{color}"
        android:strokeWidth="{_f(s.width)}"
        android:strokeLineCap="round"
        android:strokeLineJoin="round"
        android:pathData="{s.path_data()}" />"""
        for s in strokes
    )
    return f"""<?xml version="1.0" encoding="utf-8"?>
<!-- {comment}
     Generated by tool/icon_gen.py (DNT-33); edit the generator, not this file. -->
<vector xmlns:android="http://schemas.android.com/apk/res/android"
    android:width="108dp"
    android:height="108dp"
    android:viewportWidth="108"
    android:viewportHeight="108">
{paths}
</vector>
"""


def render_layer(strokes: list[Stroke], size: int, visible: float = 72.0) -> Image.Image:
    """Background + mark, cropped to the visible [visible] dp of 108."""
    ss = 4
    px = size * ss
    scale = px / visible
    off = (108.0 - visible) / 2
    img = Image.new("RGB", (px, px), BACKGROUND)
    draw = ImageDraw.Draw(img)
    for s in strokes:
        pts = [((x - off) * scale, (y - off) * scale) for x, y in s.points]
        w = s.width * scale
        draw.line(pts, fill=MARK, width=round(w))
        for x, y in pts:  # round caps and joins
            draw.ellipse([x - w / 2, y - w / 2, x + w / 2, y + w / 2], fill=MARK)
    return img.resize((size, size), Image.LANCZOS)


def mask(size: int, shape: str) -> Image.Image:
    ss = 4
    px = size * ss
    m = Image.new("L", (px, px), 0)
    d = ImageDraw.Draw(m)
    if shape == "circle":
        d.ellipse([0, 0, px - 1, px - 1], fill=255)
    elif shape == "rounded":
        d.rounded_rectangle([0, 0, px - 1, px - 1], radius=px * 0.22, fill=255)
    else:  # squircle, superellipse n = 4
        n = 4.0
        pts = []
        for i in range(720):
            t = 2 * math.pi * i / 720
            c, s = math.cos(t), math.sin(t)
            x = math.copysign(abs(c) ** (2 / n), c)
            y = math.copysign(abs(s) ** (2 / n), s)
            pts.append(((x + 1) / 2 * (px - 1), (y + 1) / 2 * (px - 1)))
        d.polygon(pts, fill=255)
    return m.resize((size, size), Image.LANCZOS)


def masked(strokes: list[Stroke], size: int, shape: str) -> Image.Image:
    icon = render_layer(strokes, size).convert("RGBA")
    icon.putalpha(mask(size, shape))
    return icon


def wallpaper(w: int, h: int) -> Image.Image:
    """A plain two-tone backdrop so the black icon edge is visible."""
    img = Image.new("RGB", (w, h), (0x3A, 0x41, 0x4C))
    ImageDraw.Draw(img).rectangle([0, h // 2, w, h], fill=(0xE6, 0xE2, 0xDA))
    return img


def masks_sheet(strokes: list[Stroke]) -> Image.Image:
    shapes = ["circle", "rounded", "squircle"]
    big, small, gap = 192, 48, 40
    w = gap + len(shapes) * (big + gap)
    h = 2 * (big + small + 3 * gap)
    sheet = wallpaper(w, h)
    for row in range(2):
        top = row * (big + small + 3 * gap) + gap
        for i, shape in enumerate(shapes):
            x = gap + i * (big + gap)
            sheet.paste(masked(strokes, big, shape), (x, top), masked(strokes, big, shape))
            sx = x + (big - small) // 2
            sy = top + big + gap
            sheet.paste(masked(strokes, small, shape), (sx, sy), masked(strokes, small, shape))
    return sheet


def overview(all_variants: dict[str, list[Stroke]], chosen: str) -> Image.Image:
    cell, gap = 256, 32
    w = gap + len(all_variants) * (cell + gap)
    h = cell + 2 * gap + 120
    sheet = wallpaper(w, h)
    draw = ImageDraw.Draw(sheet)
    font = ImageFont.load_default()
    for i, (name, strokes) in enumerate(all_variants.items()):
        x = gap + i * (cell + gap)
        icon = masked(strokes, cell, "squircle")
        sheet.paste(icon, (x, gap), icon)
        small = masked(strokes, 48, "circle")
        sheet.paste(small, (x + (cell - 48) // 2, cell + gap + 24), small)
        label = name.upper() + (" (varsayilan)" if name == chosen else "")
        draw.text((x, cell + gap + 84), label, fill=(20, 20, 20), font=font)
    return sheet


def relative_luminance(rgb: tuple[int, int, int]) -> float:
    def lin(c: int) -> float:
        v = c / 255
        return v / 12.92 if v <= 0.03928 else ((v + 0.055) / 1.055) ** 2.4

    r, g, b = (lin(c) for c in rgb)
    return 0.2126 * r + 0.7152 * g + 0.0722 * b


def contrast(a: tuple[int, int, int], b: tuple[int, int, int]) -> float:
    la, lb = sorted((relative_luminance(a), relative_luminance(b)), reverse=True)
    return (la + 0.05) / (lb + 0.05)


LEGACY = {"mdpi": 48, "hdpi": 72, "xhdpi": 96, "xxhdpi": 144, "xxxhdpi": 192}


def main() -> None:
    parser = argparse.ArgumentParser()
    parser.add_argument("--variant", default="a", choices=sorted(VARIANTS))
    chosen = parser.parse_args().variant

    all_variants = {name: build() for name, build in VARIANTS.items()}
    DOCS.mkdir(parents=True, exist_ok=True)
    for name, strokes in all_variants.items():
        reach = check_safe_zone(name, strokes)
        print(f"variant {name}: outermost point {reach:.1f} dp of {SAFE_RADIUS} (safe)")
        (DOCS / f"variant_{name}_foreground.xml").write_text(
            vector_xml(strokes, MARK_HEX, f"Launcher icon variant {name.upper()}."),
            encoding="utf-8",
        )
        render_layer(strokes, 512).save(DOCS / f"variant_{name}_512.png")
        masks_sheet(strokes).save(DOCS / f"variant_{name}_masks.png")
    overview(all_variants, chosen).save(DOCS / "variants.png")

    strokes = all_variants[chosen]
    drawable = RES / "drawable"
    (drawable / "ic_launcher_foreground.xml").write_text(
        vector_xml(strokes, MARK_HEX, f"Launcher icon foreground, variant {chosen.upper()}."),
        encoding="utf-8",
    )
    (drawable / "ic_launcher_monochrome.xml").write_text(
        vector_xml(
            strokes,
            "#FF000000",
            f"Themed icon (Android 13+) of variant {chosen.upper()}; the system tints it.",
        ),
        encoding="utf-8",
    )
    for density, size in LEGACY.items():
        folder = RES / f"mipmap-{density}"
        folder.mkdir(exist_ok=True)
        masked(strokes, size, "rounded").save(folder / "ic_launcher.png")
        masked(strokes, size, "circle").save(folder / "ic_launcher_round.png")
    print(f"chosen variant: {chosen}")
    print(f"contrast {MARK_HEX[3:]} on #000000: {contrast(MARK, BACKGROUND):.2f}:1")


if __name__ == "__main__":
    main()
