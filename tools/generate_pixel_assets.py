#!/usr/bin/env python3
"""
Generiert das komplette 2D-Pixelart-Asset-Paket für SchlamAssel (PNG, RGBA).
Palette und Maße entsprechen der Projektspezifikation.
"""
from __future__ import annotations

from pathlib import Path

from PIL import Image, ImageDraw

ROOT = Path(__file__).resolve().parents[1]
OUT = ROOT / "assets"

# --- Palette (hex aus Spec) ---
BLACK = (0, 0, 0, 255)
MOOS = (0x4A, 0x7C, 0x59, 255)
MOOS_HI = (0x5A, 0x8C, 0x69, 255)
KORK = (0x8B, 0x73, 0x55, 255)
KORK_D = (0x6B, 0x53, 0x40, 255)
KIES = (0x6B, 0x7A, 0x8F, 255)
KIES_HI = (0x85, 0x92, 0xA5, 255)
LAMPE = (0xF4, 0xC4, 0x30, 255)
FEUCHT = (0x7A, 0x5E, 0x9A, 255)
FEUCHT_D = (0x5A, 0x3E, 0x7A, 255)
PAPPE = (0xD9, 0xA6, 0x6D, 255)
PAPPE_D = (0xB0, 0x7A, 0x45, 255)
TERRA = (0x2D, 0x3B, 0x45, 255)
TERRA_HI = (0x3D, 0x4F, 0x5C, 255)
SCHATTEN = (0x5A, 0x4F, 0x4A, 255)
METALL = (0x9A, 0xA0, 0xA8, 255)
METALL_HI = (0xD0, 0xD6, 0xDE, 255)
BLAU_ASS = (0x6A, 0x9C, 0xC8, 255)
BLAU_ASS_D = (0x4A, 0x6C, 0x98, 255)
WEISS_HI = (0xEE, 0xEE, 0xEE, 255)
RED = (0xC4, 0x45, 0x48, 255)
GRUEN_BTN = (0x3A, 0x8C, 0x55, 255)
GRAU_BTN = (0x6B, 0x6F, 0x72, 255)


def new_img(w: int, h: int) -> Image.Image:
    return Image.new("RGBA", (w, h), (0, 0, 0, 0))


def save(img: Image.Image, *parts: str) -> None:
    path = OUT.joinpath(*parts)
    path.parent.mkdir(parents=True, exist_ok=True)
    img.save(path, "PNG")


def thick_outline_ellipse(
    draw: ImageDraw.ImageDraw,
    box: tuple[int, int, int, int],
    fill: tuple[int, int, int, int],
    outline: tuple[int, int, int, int] = BLACK,
    width: int = 2,
) -> None:
    draw.ellipse(box, fill=fill, outline=outline, width=width)


def thick_outline_roundrect(
    draw: ImageDraw.ImageDraw,
    box: tuple[int, int, int, int],
    fill: tuple[int, int, int, int],
    radius: int,
    outline: tuple[int, int, int, int] = BLACK,
    width: int = 2,
) -> None:
    draw.rounded_rectangle(box, radius=radius, fill=fill, outline=outline, width=width)


# --- Asseln 24x24 ---
# Design: organic, segmented, sympathetic silhouette, high recognition.
# Each isopod has: head with eyes + antennae, 4-5 visible tergite segments,
# 3-4 pairs of tiny legs, and a distinct body shape per character.


def _draw_legs(
    d: ImageDraw.ImageDraw, cx: int, cy: int, n: int, spread: int, frame: int,
    col: tuple[int, int, int, int] = BLACK,
) -> None:
    """Draw n pairs of tiny legs beneath the body."""
    step = spread // max(n - 1, 1)
    start_x = cx - spread // 2
    for i in range(n):
        lx = start_x + i * step
        wobble = (1 if (i + frame) % 2 == 0 else -1)
        d.line([(lx, cy), (lx + wobble, cy + 2)], fill=col, width=1)
        d.line([(lx, cy), (lx - wobble, cy + 2)], fill=col, width=1)  # mirror pair


def _draw_antennae(
    d: ImageDraw.ImageDraw, cx: int, top_y: int, spread: int, length: int,
    frame: int, col: tuple[int, int, int, int], outline: tuple[int, int, int, int] = BLACK,
) -> None:
    """Draw a pair of antennae from head top, slightly animated."""
    sway = frame - 1  # -1, 0, 1
    # Left antenna
    lx, ly = cx - spread, top_y
    d.line([(lx, ly), (lx - 2 + sway, ly - length)], fill=outline, width=1)
    d.point((lx - 2 + sway, ly - length), col)
    # Right antenna
    rx = cx + spread
    d.line([(rx, ly), (rx + 2 + sway, ly - length)], fill=outline, width=1)
    d.point((rx + 2 + sway, ly - length), col)


def _draw_eyes(
    d: ImageDraw.ImageDraw, cx: int, ey: int, spread: int,
    col: tuple[int, int, int, int] = (0xEE, 0xEE, 0xEE, 255),
) -> None:
    """Draw two small dot eyes."""
    d.point((cx - spread, ey), col)
    d.point((cx + spread, ey), col)


def _draw_segments(
    d: ImageDraw.ImageDraw, cx: int, start_y: int, width: int, n: int,
    col_hi: tuple[int, int, int, int], col_lo: tuple[int, int, int, int],
    taper: float = 0.85,
) -> None:
    """Draw overlapping tergite segments, tapering towards tail."""
    seg_h = 2
    for i in range(n):
        w = max(2, int(width * (1.0 - i * (1.0 - taper) / n)))
        y = start_y + i * seg_h
        x0 = cx - w // 2
        x1 = cx + w // 2
        fill = col_hi if i % 2 == 0 else col_lo
        d.rectangle((x0, y, x1, y + 1), fill=fill)
        # Segment divider line
        d.line([(x0 + 1, y), (x1 - 1, y)], fill=col_lo if i % 2 == 0 else col_hi, width=1)


def sprite_moosblitz(frame: int) -> Image.Image:
    """Moosblitz: sleek, fast, streamlined oval. Moss green with bright highlights."""
    im = new_img(24, 24)
    d = ImageDraw.Draw(im)
    ox = frame - 1  # motion offset
    cx, cy = 12 + ox, 13
    # Body outline: elongated oval (speed silhouette)
    d.ellipse((cx - 9, cy - 5, cx + 9, cy + 5), fill=MOOS, outline=BLACK)
    # Head bump
    d.ellipse((cx - 9, cy - 4, cx - 4, cy + 3), fill=MOOS_HI, outline=BLACK)
    _draw_eyes(d, cx - 7, cy - 1, 1)
    # Tergite segments on main body
    for i in range(5):
        sx = cx - 3 + i * 3
        shade = MOOS_HI if i % 2 == 0 else MOOS
        d.line([(sx, cy - 4), (sx, cy + 4)], fill=shade, width=1)
    # Segment divider arcs (overlapping plates)
    for i in range(4):
        sx = cx - 2 + i * 3
        d.line([(sx, cy - 3), (sx, cy + 3)], fill=BLACK, width=1)
    # Tail taper
    d.polygon([(cx + 7, cy - 2), (cx + 10, cy), (cx + 7, cy + 2)], fill=MOOS, outline=BLACK)
    # Legs
    _draw_legs(d, cx, cy + 5, 4, 12, frame)
    # Antennae (long, swept back = speed)
    _draw_antennae(d, cx - 7, cy - 4, 1, 4, frame, MOOS_HI)
    # Speed highlight streak
    d.point((cx + 4, cy - 3), MOOS_HI)
    d.point((cx + 6, cy - 2), MOOS_HI)
    return im


def sprite_kork_karl(frame: int) -> Image.Image:
    """Kork Karl: wide, heavy, armored. Broad rounded rectangle with thick plates."""
    im = new_img(24, 24)
    d = ImageDraw.Draw(im)
    ox = frame % 2  # slight lumber
    cx, cy = 12, 14
    # Body: wide, low, armored roundrect
    thick_outline_roundrect(d, (3 + ox, 8, 21 + ox, 19), KORK, 3)
    # Head: broad, flat
    d.rounded_rectangle((3 + ox, 7, 10 + ox, 15), radius=2, fill=KORK, outline=BLACK)
    _draw_eyes(d, 6 + ox, 9, 2, WEISS_HI)
    # Thick armor segments (wide plates)
    for i in range(4):
        sx = 10 + ox + i * 3
        top_col = KORK if i % 2 == 0 else KORK_D
        d.rectangle((sx, 9, sx + 2, 18), fill=top_col)
        d.line([(sx, 9), (sx, 18)], fill=BLACK, width=1)
    # Reinforced ridge down center
    d.line([(6 + ox, 12), (20 + ox, 12)], fill=KORK_D, width=1)
    # Legs (stubby)
    _draw_legs(d, cx + ox, 19, 12, 4, frame)
    # Short thick antennae
    _draw_antennae(d, 6 + ox, 7, 2, 3, frame, KORK)
    # Armor texture dots
    d.point((8 + ox, 10), KORK_D)
    d.point((14 + ox, 16), KORK_D)
    d.point((18 + ox, 11), KORK_D)
    return im


def sprite_kies_kaethe(frame: int) -> Image.Image:
    """Kies Käthe: medium build, rough texture, embedded pebbles on shell."""
    im = new_img(24, 24)
    d = ImageDraw.Draw(im)
    wobble = 1 if frame == 1 else -1 if frame == 2 else 0
    cx, cy = 12 + wobble, 13
    # Body: slightly bumpy oval
    d.ellipse((cx - 8, cy - 5, cx + 8, cy + 5), fill=KIES, outline=BLACK)
    # Head
    d.ellipse((cx - 8, cy - 4, cx - 3, cy + 3), fill=KIES_HI, outline=BLACK)
    _draw_eyes(d, cx - 6, cy - 1, 1)
    # Segments with pebble texture
    for i in range(4):
        sx = cx - 2 + i * 3
        d.line([(sx, cy - 3), (sx, cy + 3)], fill=BLACK, width=1)
    # Embedded pebbles (signature feature)
    PEBBLE = (0x9A, 0xA6, 0xB8, 255)
    PEBBLE_D = (0x5A, 0x66, 0x78, 255)
    pebbles = [(-3, -2), (1, 0), (4, -1), (6, 1), (-1, 3)]
    for px2, py2 in pebbles:
        d.rectangle((cx + px2, cy + py2, cx + px2 + 1, cy + py2 + 1), fill=PEBBLE, outline=PEBBLE_D)
    # Rough texture noise
    for nx, ny in [(-5, 1), (2, -3), (5, 2), (-2, 4)]:
        d.point((cx + nx, cy + ny), KIES_HI)
    # Tail
    d.polygon([(cx + 6, cy - 2), (cx + 9, cy), (cx + 6, cy + 2)], fill=KIES, outline=BLACK)
    # Legs
    _draw_legs(d, cx, cy + 5, 4, 12, frame)
    # Antennae
    _draw_antennae(d, cx - 6, cy - 4, 1, 3, frame, KIES_HI)
    return im


def sprite_kugelmax(frame: int) -> Image.Image:
    """Kugelmax: pill bug, can roll into a ball. Rounder, metallic, dome-shaped."""
    im = new_img(24, 24)
    d = ImageDraw.Draw(im)
    cx, cy = 12, 12
    if frame == 2:
        # Rolled-up ball form
        r = 7
        d.ellipse((cx - r, cy - r, cx + r, cy + r), fill=METALL, outline=BLACK)
        # Concentric segment arcs (rolled plates)
        for i, a_start in enumerate(range(30, 330, 50)):
            col = METALL_HI if i % 2 == 0 else METALL
            d.arc((cx - r + 1, cy - r + 1, cx + r - 1, cy + r - 1),
                  start=a_start, end=a_start + 40, fill=col, width=1)
        # Highlight dome
        d.point((cx - 2, cy - 3), METALL_HI)
        d.point((cx - 1, cy - 4), METALL_HI)
    else:
        # Unrolled: high dome, round body
        bob = 1 if frame == 1 else 0
        # Body: tall dome oval
        d.ellipse((cx - 7, cy - 6 + bob, cx + 7, cy + 5 + bob), fill=METALL, outline=BLACK)
        # Head
        d.ellipse((cx - 7, cy - 4 + bob, cx - 2, cy + 3 + bob), fill=METALL_HI, outline=BLACK)
        _draw_eyes(d, cx - 5, cy - 1 + bob, 1)
        # Dome segments (curved, high profile)
        for i in range(5):
            sx = cx - 2 + i * 2
            shade = METALL_HI if i % 2 == 0 else METALL
            d.line([(sx, cy - 4 + bob), (sx, cy + 3 + bob)], fill=shade, width=1)
            d.line([(sx, cy - 3 + bob), (sx, cy + 2 + bob)], fill=BLACK, width=1)
        # Metallic highlight on dome top
        d.line([(cx - 3, cy - 5 + bob), (cx + 2, cy - 5 + bob)], fill=METALL_HI, width=1)
        # Tail
        d.polygon([(cx + 5, cy - 1 + bob), (cx + 8, cy + 1 + bob), (cx + 5, cy + 3 + bob)],
                  fill=METALL, outline=BLACK)
        # Legs (short, retractable)
        _draw_legs(d, cx, cy + 5 + bob, 3, 10, frame)
        # Short antennae
        _draw_antennae(d, cx - 5, cy - 4 + bob, 1, 3, frame, METALL_HI)
    return im


def sprite_schwarm_susi(frame: int) -> Image.Image:
    """Schwarm Susi: slender, agile, long antennae. Social/pack creature."""
    im = new_img(24, 24)
    d = ImageDraw.Draw(im)
    lean = frame - 1
    cx, cy = 12 + lean, 13
    # Body: slender, elongated
    d.ellipse((cx - 7, cy - 4, cx + 7, cy + 4), fill=BLAU_ASS, outline=BLACK)
    # Head: small, alert
    d.ellipse((cx - 7, cy - 3, cx - 3, cy + 2), fill=BLAU_ASS, outline=BLACK)
    # Big expressive eyes (social = communicative)
    d.point((cx - 6, cy - 1), WEISS_HI)
    d.point((cx - 4, cy - 1), WEISS_HI)
    d.point((cx - 6, cy), BLACK)
    d.point((cx - 4, cy), BLACK)
    # Delicate segments (thinner lines)
    for i in range(5):
        sx = cx - 2 + i * 2
        shade = BLAU_ASS if i % 2 == 0 else BLAU_ASS_D
        d.line([(sx, cy - 3), (sx, cy + 3)], fill=shade, width=1)
    for i in range(4):
        sx = cx - 1 + i * 2
        d.line([(sx, cy - 2), (sx, cy + 2)], fill=BLACK, width=1)
    # Tail (elegant taper)
    d.polygon([(cx + 5, cy - 1), (cx + 9, cy), (cx + 5, cy + 1)], fill=BLAU_ASS_D, outline=BLACK)
    # Long, expressive antennae (signature feature - extra long)
    sway = frame - 1
    d.line([(cx - 6, cy - 3), (cx - 10 + sway, cy - 8)], fill=BLACK, width=1)
    d.line([(cx - 4, cy - 3), (cx - 7 + sway, cy - 9)], fill=BLACK, width=1)
    d.point((cx - 10 + sway, cy - 8), BLAU_ASS)
    d.point((cx - 7 + sway, cy - 9), BLAU_ASS)
    # Legs (nimble, thin)
    _draw_legs(d, cx, cy + 4, 4, 10, frame)
    return im


def sprite_troepfel_toni(frame: int) -> Image.Image:
    """Troepfel Toni: moisture-loving, slightly bulbous, glistening surface."""
    im = new_img(24, 24)
    d = ImageDraw.Draw(im)
    bob = frame % 2
    cx, cy = 12, 13 + bob
    # Body: plump, rounded (moisture = well-fed)
    d.ellipse((cx - 8, cy - 6, cx + 7, cy + 5), fill=FEUCHT, outline=BLACK)
    # Head: rounded
    d.ellipse((cx - 8, cy - 5, cx - 3, cy + 3), fill=FEUCHT, outline=BLACK)
    _draw_eyes(d, cx - 6, cy - 2, 1)
    # Moist/glistening segments
    for i in range(5):
        sx = cx - 2 + i * 3
        shade = FEUCHT if i % 2 == 0 else FEUCHT_D
        d.line([(sx, cy - 4), (sx, cy + 3)], fill=shade, width=1)
        d.line([(sx, cy - 3), (sx, cy + 2)], fill=BLACK, width=1)
    # Moisture droplets on shell (signature feature)
    DROPLET = (0x9A, 0x8E, 0xBA, 200)
    DROPLET_HI = (0xBB, 0xAA, 0xDD, 220)
    drops = [(-4, -3), (0, -4), (3, -2), (5, 0), (-2, 2)]
    for dx, dy in drops:
        d.point((cx + dx, cy + dy), DROPLET_HI)
    # Slightly wet sheen highlight
    d.line([(cx - 5, cy - 4), (cx + 2, cy - 4)], fill=DROPLET_HI, width=1)
    # Tail
    d.polygon([(cx + 5, cy - 2), (cx + 8, cy), (cx + 5, cy + 2)], fill=FEUCHT_D, outline=BLACK)
    # Legs
    _draw_legs(d, cx, cy + 5, 4, 12, frame)
    # Antennae (medium, slightly droopy)
    sway = frame - 1
    d.line([(cx - 6, cy - 5), (cx - 8 + sway, cy - 8)], fill=BLACK, width=1)
    d.line([(cx - 4, cy - 5), (cx - 5 + sway, cy - 9)], fill=BLACK, width=1)
    d.point((cx - 8 + sway, cy - 8), FEUCHT)
    d.point((cx - 5 + sway, cy - 9), FEUCHT)
    return im


ASSEL_SPECS: dict[str, object] = {
    "moosblitz": sprite_moosblitz,
    "kork_karl": sprite_kork_karl,
    "kies_kaethe": sprite_kies_kaethe,
    "kugelmax": sprite_kugelmax,
    "schwarm_susi": sprite_schwarm_susi,
    "troepfel_toni": sprite_troepfel_toni,
}


def gen_assels() -> None:
    for name, fn in ASSEL_SPECS.items():
        for i, suffix in enumerate(["idle", "move_1", "move_2"]):
            img = fn(i)  # type: ignore[operator]
            save(img, "assels", f"{name}_{suffix}.png")


CELL = 24
SHEET_COLS = 4
SHEET_ROWS = 6


def _shift_frame(im: Image.Image, dx: int, dy: int) -> Image.Image:
    out = new_img(CELL, CELL)
    out.paste(im, (dx, dy), im)
    return out


def _squash_frame(im: Image.Image, scale_y: float) -> Image.Image:
    h = max(10, int(CELL * scale_y))
    w = max(12, int(CELL * 0.92))
    resized = im.resize((w, h), Image.Resampling.NEAREST)
    out = new_img(CELL, CELL)
    ox = (CELL - w) // 2
    y_off = CELL - h - 2
    out.paste(resized, (ox, y_off), resized)
    return out


def _paste_cell(sheet: Image.Image, col: int, row: int, cell: Image.Image) -> None:
    sheet.paste(cell, (col * CELL, row * CELL), cell)


def master_sheet_for(name: str, fn: object) -> Image.Image:
    """6×4 Raster à 24px: idle, run, hit, special, win, lose (Godot-Slice-tauglich)."""
    f = fn  # type: ignore[assignment]
    f0, f1, f2 = f(0), f(1), f(2)
    sheet = new_img(SHEET_COLS * CELL, SHEET_ROWS * CELL)
    # Reihe 0: idle (3 + Pad)
    for c, im in enumerate([f0, f1, f2, f0]):
        _paste_cell(sheet, c, 0, im)
    # Reihe 1: run / scuttle
    for c, im in enumerate([f0, f1, f2, f1]):
        _paste_cell(sheet, c, 1, im)
    # Reihe 2: hit / stumble
    h0, h1, h2 = _shift_frame(f1, -2, 0), f2, _shift_frame(f1, 2, 0)
    for c, im in enumerate([h0, h1, h2, h0]):
        _paste_cell(sheet, c, 2, im)
    # Reihe 3: special / roll
    for c, im in enumerate([f2, f0, f1, f2]):
        _paste_cell(sheet, c, 3, im)
    # Reihe 4: win
    for c, im in enumerate([f0, f1, f0, f0]):
        _paste_cell(sheet, c, 4, im)
    # Reihe 5: lose / exhausted
    l0, l1 = _squash_frame(f0, 0.78), _squash_frame(f0, 0.7)
    for c, im in enumerate([l0, l1, l1, l0]):
        _paste_cell(sheet, c, 5, im)
    return sheet


def gen_assel_master_sheets() -> None:
    for name, fn in ASSEL_SPECS.items():
        save(master_sheet_for(name, fn), "assels", f"{name}_master_sheet.png")


# --- Traits 16x16 ---


def trait_icon(kind: str) -> Image.Image:
    """Trait icons: minimal, iconic, strong contrast, instantly readable at 16x16."""
    im = new_img(16, 16)
    d = ImageDraw.Draw(im)
    # Dark background circle for contrast
    d.ellipse((1, 1, 14, 14), fill=(0x22, 0x28, 0x2A, 255), outline=BLACK)
    if kind == "mooslaeufer":
        # Foot/boot on moss = speed on moss
        d.polygon([(5, 5), (11, 5), (12, 10), (4, 10)], fill=MOOS, outline=MOOS_HI)
        d.line([(6, 11), (10, 11)], fill=MOOS_HI, width=1)  # ground
        # Speed lines
        d.point((3, 6), MOOS_HI)
        d.point((3, 8), MOOS_HI)
    elif kind == "einroller":
        # Spiral/ball = rolling defense
        d.ellipse((4, 4, 12, 12), fill=METALL, outline=METALL_HI)
        d.arc((5, 5, 11, 11), 40, 300, fill=BLACK, width=1)
        d.point((7, 6), METALL_HI)  # highlight
    elif kind == "tunnelblick":
        # Eye/crosshair = focused vision
        d.ellipse((4, 4, 12, 12), fill=TERRA, outline=WEISS_HI)
        d.ellipse((6, 6, 10, 10), fill=SCHATTEN, outline=WEISS_HI)
        d.point((8, 8), WEISS_HI)  # pupil highlight
    elif kind == "pulkgeist":
        # Three figures = pack/swarm
        for i, x in enumerate((4, 8, 12)):
            col = BLAU_ASS if i == 1 else BLAU_ASS_D
            d.line([(x, 5), (x, 11)], fill=col, width=2)
            d.point((x, 4), col)  # head dot
    elif kind == "lampenpanik":
        # Lamp with alarm rays = panic under light
        d.ellipse((6, 3, 10, 7), fill=LAMPE, outline=BLACK)
        d.line([(8, 8), (8, 11)], fill=SCHATTEN, width=1)  # pole
        # Alarm rays
        d.point((4, 4), LAMPE)
        d.point((12, 4), LAMPE)
        d.point((5, 8), RED)
        d.point((11, 8), RED)
    elif kind == "restefresser":
        # Open mouth with crumbs = eating leftovers
        d.arc((4, 4, 12, 12), 30, 330, fill=PAPPE, width=2)
        # Crumbs
        d.point((5, 9), PAPPE_D)
        d.point((8, 11), PAPPE)
        d.point((11, 8), PAPPE_D)
    elif kind == "sprintreflex":
        # Lightning bolt = burst of speed
        d.polygon([(6, 3), (10, 3), (8, 7), (11, 7), (5, 13), (7, 8), (4, 8)],
                  fill=LAMPE, outline=BLACK)
    elif kind == "feuchtigkeitsfan":
        # Water droplet = moisture affinity
        d.polygon([(8, 3), (5, 9), (8, 12), (11, 9)], fill=FEUCHT, outline=BLACK)
        d.point((7, 7), (0x9A, 0x8E, 0xBA, 255))  # highlight
        d.point((8, 5), WEISS_HI)
    elif kind == "korkpanzer":
        # Shield shape = armor
        d.polygon([(8, 3), (3, 5), (3, 9), (8, 13), (13, 9), (13, 5)],
                  fill=KORK, outline=BLACK)
        d.line([(8, 5), (8, 11)], fill=KORK_D, width=1)
        d.line([(5, 7), (11, 7)], fill=KORK_D, width=1)  # cross
    elif kind == "stressresistenz":
        # Heart/zen circle = calm under pressure
        d.ellipse((4, 4, 12, 12), fill=TERRA, outline=RED)
        # Steady line (flatline = calm)
        d.line([(3, 8), (6, 8), (8, 5), (10, 8), (13, 8)], fill=RED, width=1)
    else:
        d.rectangle((3, 3, 13, 13), outline=WEISS_HI, width=1)
    return im


def gen_traits() -> None:
    keys = [
        "mooslaeufer",
        "einroller",
        "tunnelblick",
        "pulkgeist",
        "lampenpanik",
        "restefresser",
        "sprintreflex",
        "feuchtigkeitsfan",
        "korkpanzer",
        "stressresistenz",
    ]
    for k in keys:
        save(trait_icon(k), "traits", f"{k}.png")


# --- Tracks 32x32 ---


def tile_noise(im: Image.Image, col: tuple[int, int, int, int], n: int, seed: int = 0) -> None:
    px = im.load()
    w, h = im.size
    s = seed
    for _ in range(n):
        s = (s * 1103515245 + 12345) & 0x7FFFFFFF
        x, y = s % w, (s // w) % h
        if px[x, y][3] == 0:
            continue
        px[x, y] = col


def track_moss_oval() -> Image.Image:
    """Lush moss surface: varied green tones, tiny leaves, dew droplets."""
    im = new_img(32, 32)
    px = im.load()
    MOSS_BASE = (0x3E, 0x6A, 0x4A, 255)
    MOSS_MID = (0x4A, 0x7C, 0x59, 255)
    MOSS_LT = (0x5A, 0x8C, 0x69, 255)
    MOSS_DK = (0x2E, 0x52, 0x3A, 255)
    # Base texture: dithered moss
    for y in range(32):
        for x in range(32):
            n = ((x * 11 + y * 7) ^ (x * y * 3)) % 12
            if n < 3:
                px[x, y] = MOSS_DK
            elif n < 7:
                px[x, y] = MOSS_BASE
            elif n < 10:
                px[x, y] = MOSS_MID
            else:
                px[x, y] = MOSS_LT
    d = ImageDraw.Draw(im)
    # Tiny leaf clusters
    LEAF = (0x5E, 0x9E, 0x6E, 255)
    LEAF_D = (0x3A, 0x6E, 0x4A, 255)
    leaves = [(4, 6), (14, 3), (26, 8), (8, 18), (20, 22), (28, 14), (2, 28), (16, 28)]
    for lx, ly in leaves:
        d.point((lx, ly), LEAF)
        d.point((lx + 1, ly), LEAF_D)
        d.point((lx, ly + 1), LEAF_D)
    # Dew droplets (tiny bright spots)
    DEW = (0x8A, 0xCC, 0xAA, 200)
    dew = [(10, 10), (22, 5), (6, 24), (18, 16), (30, 26)]
    for dx, dy in dew:
        d.point((dx, dy), DEW)
    # Track edge markers: faint dotted lines top and bottom
    EDGE = (0x2A, 0x44, 0x32, 255)
    for x in range(0, 32, 4):
        px[x, 0] = EDGE
        px[x, 31] = EDGE
    return im


def track_cork_spiral() -> Image.Image:
    """Cork/bark surface: organic grain patterns, knots, dark crevices."""
    im = new_img(32, 32)
    px = im.load()
    BARK_BASE = (0x8B, 0x73, 0x55, 255)
    BARK_LT = (0x9B, 0x83, 0x65, 255)
    BARK_DK = (0x6B, 0x53, 0x40, 255)
    BARK_VDK = (0x4E, 0x3A, 0x2C, 255)
    # Base: bark noise texture
    for y in range(32):
        for x in range(32):
            # Horizontal grain bias
            n = ((x * 3 + y * 17) ^ ((x + 5) * (y + 3))) % 16
            if n < 3:
                px[x, y] = BARK_VDK
            elif n < 7:
                px[x, y] = BARK_DK
            elif n < 12:
                px[x, y] = BARK_BASE
            else:
                px[x, y] = BARK_LT
    d = ImageDraw.Draw(im)
    # Horizontal grain lines (bark grows in rings)
    for gy in range(0, 32, 5):
        offset = (gy * 3) % 6
        for gx in range(offset, 32, 2):
            if ((gx + gy) * 7) % 5 != 0:
                d.point((gx, gy), BARK_DK)
    # Cork knots (small dark circles)
    knots = [(8, 10), (22, 6), (14, 24), (28, 18)]
    for kx, ky in knots:
        d.ellipse((kx - 1, ky - 1, kx + 1, ky + 1), fill=BARK_VDK, outline=BARK_DK)
    # Crevice lines
    d.line([(4, 14), (10, 16), (14, 14)], fill=BARK_VDK, width=1)
    d.line([(20, 26), (26, 28), (30, 26)], fill=BARK_VDK, width=1)
    # Subtle highlight streaks
    d.point((6, 4), BARK_LT)
    d.point((18, 12), BARK_LT)
    d.point((26, 2), BARK_LT)
    return im


def track_gravel_channel() -> Image.Image:
    """Gravel channel: varied pebbles of different sizes and tones, sand base."""
    im = new_img(32, 32)
    px = im.load()
    SAND = (0x7A, 0x88, 0x96, 255)
    SAND_D = (0x5E, 0x6C, 0x7A, 255)
    SAND_LT = (0x8A, 0x98, 0xA6, 255)
    # Sandy base with noise
    for y in range(32):
        for x in range(32):
            n = ((x * 13 + y * 9) ^ (x * y)) % 10
            if n < 3:
                px[x, y] = SAND_D
            elif n < 7:
                px[x, y] = SAND
            else:
                px[x, y] = SAND_LT
    d = ImageDraw.Draw(im)
    PEBBLE_COLORS = [
        ((0x85, 0x92, 0xA5, 255), (0x6B, 0x7A, 0x8F, 255)),  # blue-grey
        ((0x9A, 0x96, 0x90, 255), (0x7A, 0x76, 0x70, 255)),  # warm grey
        ((0xA5, 0x9C, 0x8E, 255), (0x80, 0x78, 0x6C, 255)),  # tan
        ((0x78, 0x82, 0x92, 255), (0x58, 0x62, 0x72, 255)),  # dark slate
    ]
    # Large pebbles (3-4px)
    lg_pebbles = [(3, 4), (14, 2), (24, 6), (8, 16), (20, 14), (28, 22), (4, 26), (16, 28)]
    for i, (px2, py2) in enumerate(lg_pebbles):
        hi, lo = PEBBLE_COLORS[i % len(PEBBLE_COLORS)]
        d.ellipse((px2, py2, px2 + 3, py2 + 2), fill=hi, outline=lo)
        d.point((px2 + 1, py2), (min(hi[0] + 20, 255), min(hi[1] + 20, 255), min(hi[2] + 20, 255), 255))
    # Small pebbles (1-2px)
    sm_pebbles = [(10, 8), (6, 12), (18, 10), (26, 16), (12, 22), (22, 26), (30, 10), (2, 20)]
    for i, (sx, sy) in enumerate(sm_pebbles):
        hi, lo = PEBBLE_COLORS[(i + 2) % len(PEBBLE_COLORS)]
        d.rectangle((sx, sy, sx + 1, sy + 1), fill=hi, outline=lo)
    # Tiny gravel specks
    specks = [(1, 9), (9, 1), (21, 19), (29, 3), (15, 7), (27, 29), (7, 30), (19, 23)]
    for sx, sy in specks:
        d.point((sx, sy), KIES_HI)
    return im


def track_cardboard() -> Image.Image:
    """Corrugated cardboard: visible fluting, tape residue, worn edges."""
    im = new_img(32, 32)
    px = im.load()
    CB_BASE = (0xD9, 0xA6, 0x6D, 255)
    CB_RIDGE = (0xC4, 0x92, 0x58, 255)
    CB_VALLEY = (0xB0, 0x7A, 0x45, 255)
    CB_LT = (0xE4, 0xB8, 0x80, 255)
    CB_EDGE = (0x98, 0x6A, 0x3C, 255)
    # Corrugated pattern: alternating ridges
    for y in range(32):
        for x in range(32):
            # Vertical fluting every 3px
            flute = x % 3
            noise = ((x * 5 + y * 11) ^ (y * 3)) % 8
            if flute == 0:
                px[x, y] = CB_VALLEY
            elif flute == 1:
                px[x, y] = CB_BASE if noise < 6 else CB_LT
            else:
                px[x, y] = CB_RIDGE
    d = ImageDraw.Draw(im)
    # Horizontal layer lines (cardboard layers)
    for ly in (10, 22):
        for lx in range(32):
            if (lx + ly) % 5 != 0:
                d.point((lx, ly), CB_EDGE)
    # Tape residue (translucent shiny patch)
    TAPE = (0xE8, 0xD8, 0xA0, 160)
    TAPE_HI = (0xF0, 0xE4, 0xC0, 140)
    d.rectangle((18, 4, 28, 8), fill=TAPE)
    d.line([(19, 5), (27, 5)], fill=TAPE_HI, width=1)
    # Worn/torn edge
    for wx in range(0, 32, 6):
        d.point((wx, 0), CB_EDGE)
        d.point((wx + 1, 31), CB_EDGE)
    # Scuff marks
    d.point((8, 14), CB_EDGE)
    d.point((24, 18), CB_EDGE)
    d.line([(12, 26), (16, 27)], fill=CB_EDGE, width=1)
    return im


def track_lamp() -> Image.Image:
    """Lamp arena: warm-lit surface with heat shimmer, lamp cone, dried patches."""
    im = new_img(32, 32)
    px = im.load()
    WARM = (0x8A, 0x6A, 0x48, 255)
    WARM_LT = (0x9A, 0x7A, 0x55, 255)
    WARM_DK = (0x6B, 0x53, 0x40, 255)
    GLOW = (0xA8, 0x88, 0x58, 255)
    # Base: warm brown with radial brightness from center (lamp above)
    cx, cy = 16, 16
    for y in range(32):
        for x in range(32):
            dist = abs(x - cx) + abs(y - cy)  # manhattan distance
            n = ((x * 7 + y * 11) ^ (x * y)) % 8
            if dist < 10:
                px[x, y] = GLOW if n < 3 else WARM_LT
            elif dist < 18:
                px[x, y] = WARM_LT if n < 4 else WARM
            else:
                px[x, y] = WARM if n < 5 else WARM_DK
    d = ImageDraw.Draw(im)
    # Lamp glow center highlight
    LAMP_CENTER = (0xF4, 0xC4, 0x30, 180)
    LAMP_SOFT = (0xD4, 0xA8, 0x28, 120)
    d.point((15, 15), LAMP_CENTER)
    d.point((16, 15), LAMP_CENTER)
    d.point((15, 16), LAMP_CENTER)
    d.point((16, 16), LAMP_CENTER)
    for dx, dy in [(-1, 0), (1, 0), (0, -1), (0, 1), (-1, -1), (1, 1)]:
        d.point((16 + dx * 2, 16 + dy * 2), LAMP_SOFT)
    # Heat shimmer lines (wavy horizontal distortion hints)
    SHIMMER = (0xB8, 0x98, 0x60, 100)
    for sy in (6, 14, 22, 28):
        for sx in range(2, 30, 4):
            d.point((sx + (sy % 3), sy), SHIMMER)
    # Dried/cracked patches (isopods don't like it too dry)
    CRACK = (0x58, 0x42, 0x30, 255)
    d.line([(4, 8), (8, 10), (6, 12)], fill=CRACK, width=1)
    d.line([(24, 22), (28, 24), (26, 26)], fill=CRACK, width=1)
    # Warm edge glow on borders
    for bx in range(32):
        if bx % 3 == 0:
            px[bx, 0] = WARM_DK
            px[bx, 31] = WARM_DK
    return im


def gen_tracks() -> None:
    save(track_moss_oval(), "tracks", "moss_oval_tile.png")
    save(track_cork_spiral(), "tracks", "cork_spiral_tile.png")
    save(track_gravel_channel(), "tracks", "gravel_channel_tile.png")
    save(track_cardboard(), "tracks", "cardboard_sprint_tile.png")
    save(track_lamp(), "tracks", "lamp_track_tile.png")


# --- UI ---


def ui_bet_button(kind: str) -> Image.Image:
    """Bet buttons: clear icon, beveled edge, color-coded."""
    im = new_img(32, 32)
    d = ImageDraw.Draw(im)
    if kind == "sieg":
        bg, bg_d, icon = GRUEN_BTN, (0x2A, 0x6C, 0x40, 255), LAMPE
    elif kind == "platz":
        bg, bg_d, icon = GRAU_BTN, (0x55, 0x59, 0x5C, 255), WEISS_HI
    else:
        bg, bg_d, icon = RED, (0x94, 0x25, 0x28, 255), WEISS_HI
    # Outer bevel
    d.rounded_rectangle((1, 1, 30, 30), radius=5, fill=bg_d, outline=BLACK)
    # Inner raised face
    d.rounded_rectangle((2, 2, 29, 28), radius=4, fill=bg)
    # Top highlight edge
    d.line([(5, 3), (26, 3)], fill=(min(bg[0]+40,255), min(bg[1]+40,255), min(bg[2]+40,255), 255), width=1)
    # Icons
    if kind == "sieg":
        # Trophy/crown symbol
        d.polygon([(16, 8), (11, 18), (21, 18)], fill=icon, outline=BLACK)
        d.rectangle((13, 18, 19, 22), fill=icon, outline=BLACK)
        d.point((16, 10), WEISS_HI)
    elif kind == "platz":
        # Podium bars
        d.rectangle((10, 14, 14, 22), fill=icon, outline=BLACK)
        d.rectangle((15, 10, 19, 22), fill=METALL_HI, outline=BLACK)
        d.rectangle((20, 16, 24, 22), fill=METALL, outline=BLACK)
    else:
        # X mark
        d.line([(11, 11), (21, 21)], fill=icon, width=2)
        d.line([(21, 11), (11, 21)], fill=icon, width=2)
    return im


def _panel_border(d: ImageDraw.ImageDraw, w: int, h: int,
                  col: tuple[int, int, int, int],
                  col_hi: tuple[int, int, int, int],
                  col_dk: tuple[int, int, int, int]) -> None:
    """Draw an ornamental panel border with corner rivets."""
    # Outer frame
    d.rectangle((0, 0, w - 1, h - 1), outline=BLACK, width=3)
    d.rectangle((3, 3, w - 4, h - 4), outline=col_dk, width=1)
    # Inner bevel highlight (top + left = light, bottom + right = dark)
    d.line([(4, 4), (w - 5, 4)], fill=col_hi, width=1)
    d.line([(4, 4), (4, h - 5)], fill=col_hi, width=1)
    d.line([(w - 5, 4), (w - 5, h - 5)], fill=col_dk, width=1)
    d.line([(4, h - 5), (w - 5, h - 5)], fill=col_dk, width=1)
    # Corner rivets
    for rx, ry in [(6, 6), (w - 8, 6), (6, h - 8), (w - 8, h - 8)]:
        d.ellipse((rx, ry, rx + 3, ry + 3), fill=col_hi, outline=col_dk)


def upgrade_card_bg(idx: int) -> Image.Image:
    """Upgrade card: ornamental border, quiet inner area, color-coded header stripe."""
    im = new_img(128, 128)
    d = ImageDraw.Draw(im)
    palettes = [
        (MOOS, MOOS_HI, (0x2E, 0x52, 0x3A, 255)),
        (FEUCHT, (0x8A, 0x6E, 0xAA, 255), FEUCHT_D),
        (PAPPE, (0xE4, 0xB8, 0x80, 255), PAPPE_D),
        (KORK, (0x9B, 0x83, 0x65, 255), KORK_D),
        (KIES, KIES_HI, (0x5A, 0x66, 0x78, 255)),
        (BLAU_ASS, (0x8A, 0xBC, 0xE0, 255), BLAU_ASS_D),
    ]
    col, col_hi, col_dk = palettes[idx % 6]
    # Background: subtle texture
    px = im.load()
    for y in range(128):
        for x in range(128):
            n = ((x * 5 + y * 3) ^ (x + y)) % 6
            r = col_dk[0] + n * 2
            g = col_dk[1] + n * 2
            b = col_dk[2] + n * 2
            px[x, y] = (min(r, 255), min(g, 255), min(b, 255), 255)
    d = ImageDraw.Draw(im)
    # Ornamental border
    _panel_border(d, 128, 128, col, col_hi, col_dk)
    # Quiet inner panel area
    d.rounded_rectangle((10, 10, 117, 117), radius=4, fill=col_dk, outline=col)
    # Color header stripe
    d.rectangle((12, 12, 115, 28), fill=col)
    d.line([(12, 13), (115, 13)], fill=col_hi, width=1)
    d.line([(12, 28), (115, 28)], fill=BLACK, width=1)
    # Content area (large quiet space for text/icons)
    d.rounded_rectangle((12, 32, 115, 115), radius=2, fill=col_dk)
    # Subtle ornament in corners of content area
    for ox, oy in [(14, 34), (111, 34), (14, 111), (111, 111)]:
        d.point((ox, oy), col)
    return im


def ui_stall_panel() -> Image.Image:
    """Stall panel: terrarium-themed, wooden shelves, mossy accent."""
    im = new_img(128, 128)
    d = ImageDraw.Draw(im)
    # Dark terrarium background
    px = im.load()
    for y in range(128):
        for x in range(128):
            n = ((x * 7 + y * 11) ^ (x * y)) % 8
            px[x, y] = (TERRA[0] + n, TERRA[1] + n, TERRA[2] + n, 255)
    d = ImageDraw.Draw(im)
    _panel_border(d, 128, 128, TERRA_HI, (0x4D, 0x5F, 0x6C, 255), (0x1D, 0x2B, 0x35, 255))
    # Wooden shelf planks
    PLANK = (0x6A, 0x56, 0x44, 255)
    PLANK_HI = (0x7A, 0x66, 0x50, 255)
    PLANK_DK = (0x4A, 0x38, 0x2C, 255)
    for sy in (36, 72, 108):
        d.rectangle((8, sy - 2, 119, sy + 2), fill=PLANK, outline=PLANK_DK)
        d.line([(10, sy - 1), (117, sy - 1)], fill=PLANK_HI, width=1)
    # Main display area
    d.rounded_rectangle((12, 14, 115, 33), radius=2, fill=(0x1D, 0x2B, 0x35, 255))
    # Mossy accent bottom
    for mx in range(10, 118, 3):
        n = (mx * 7) % 4
        if n < 2:
            d.point((mx, 120), MOOS)
            d.point((mx + 1, 121), MOOS_HI)
    return im


def ui_odds_panel() -> Image.Image:
    """Odds panel: scoreboard style, chalkboard-dark with ruled lines."""
    im = new_img(128, 128)
    d = ImageDraw.Draw(im)
    CHALK_BG = (0x2A, 0x32, 0x28, 255)
    CHALK_FRAME = (0x6B, 0x53, 0x40, 255)
    CHALK_HI = (0x7B, 0x63, 0x50, 255)
    CHALK_RULE = (0x3A, 0x44, 0x38, 255)
    # Chalkboard background with subtle grain
    px = im.load()
    for y in range(128):
        for x in range(128):
            n = ((x * 3 + y * 7) ^ (x + y * 2)) % 6
            px[x, y] = (CHALK_BG[0] + n, CHALK_BG[1] + n, CHALK_BG[2] + n, 255)
    d = ImageDraw.Draw(im)
    # Wooden frame border
    _panel_border(d, 128, 128, CHALK_FRAME, CHALK_HI, KORK_D)
    # Inner chalkboard
    d.rectangle((8, 8, 119, 119), fill=CHALK_BG, outline=CHALK_FRAME)
    # Header rule (double line)
    d.line([(12, 22), (115, 22)], fill=CHALK_RULE, width=1)
    d.line([(12, 24), (115, 24)], fill=CHALK_RULE, width=1)
    # Row rules for racer entries
    for i in range(6):
        y = 34 + i * 14
        d.line([(12, y), (115, y)], fill=CHALK_RULE, width=1)
    # Column divider for odds values
    d.line([(88, 10), (88, 117)], fill=CHALK_RULE, width=1)
    # Faint chalk dust
    for cx, cy in [(20, 40), (50, 60), (80, 90), (30, 100)]:
        d.point((cx, cy), (0x4A, 0x54, 0x48, 100))
    return im


def relic_icon(kind: str) -> Image.Image:
    """Relic icons: ornate, glowing accent, clear silhouette."""
    im = new_img(32, 32)
    d = ImageDraw.Draw(im)
    if kind == "moss":
        # Moss bush: lush green mound with tiny leaves
        d.rounded_rectangle((6, 14, 26, 26), radius=4, fill=MOOS, outline=BLACK)
        d.ellipse((8, 10, 16, 18), fill=MOOS_HI, outline=BLACK)
        d.ellipse((14, 8, 24, 16), fill=MOOS, outline=BLACK)
        # Leaf highlights
        for lx in (10, 14, 20):
            d.point((lx, 10), (0x6E, 0xAE, 0x7E, 255))
        # Glow
        d.point((18, 9), LAMPE)
    elif kind == "mist":
        # Mist sprayer: bottle with nozzle
        d.rounded_rectangle((10, 10, 22, 26), radius=2, fill=METALL, outline=BLACK)
        d.rectangle((14, 6, 18, 12), fill=METALL_HI, outline=BLACK)
        # Nozzle
        d.line([(18, 8), (24, 6)], fill=METALL, width=2)
        d.point((24, 6), METALL_HI)
        # Mist particles
        for mx, my in [(24, 4), (26, 6), (25, 8)]:
            d.point((mx, my), (FEUCHT[0], FEUCHT[1], FEUCHT[2], 160))
        # Liquid level
        d.rectangle((12, 18, 20, 24), fill=FEUCHT, outline=FEUCHT_D)
    else:
        # Lucky pebble: smooth stone with sparkle
        d.ellipse((7, 10, 25, 24), fill=KIES_HI, outline=BLACK)
        d.ellipse((9, 12, 22, 21), fill=KIES, outline=KIES_HI)
        # Smooth highlight
        d.line([(11, 13), (16, 13)], fill=(0xBA, 0xC2, 0xCC, 255), width=1)
        # Sparkle
        d.point((20, 10), LAMPE)
        d.point((19, 9), WEISS_HI)
        d.point((21, 9), WEISS_HI)
        d.point((20, 8), WEISS_HI)
    return im


def gen_ui() -> None:
    save(ui_bet_button("sieg"), "ui", "bet_sieg_btn.png")
    save(ui_bet_button("platz"), "ui", "bet_platz_btn.png")
    save(ui_bet_button("aus"), "ui", "bet_aussteiger_btn.png")
    for i in range(6):
        save(upgrade_card_bg(i), "ui", f"upgrade_card_bg_{i}.png")
    save(upgrade_card_bg(0), "ui", "upgrade_card_bg.png")
    save(ui_stall_panel(), "ui", "ui_stall_panel.png")
    save(ui_odds_panel(), "ui", "ui_odds_panel.png")
    save(relic_icon("moss"), "ui", "relic_moss_bush.png")
    save(relic_icon("mist"), "ui", "relic_mist_sprayer.png")
    save(relic_icon("pebble"), "ui", "relic_lucky_pebble.png")


# --- Race events 16x16 ---


def race_event(name: str) -> Image.Image:
    """Race event icons: minimal, color-coded, strong silhouette on dark bg."""
    im = new_img(16, 16)
    d = ImageDraw.Draw(im)
    # Dark backing for contrast
    d.ellipse((1, 1, 14, 14), fill=(0x1A, 0x20, 0x22, 220), outline=BLACK)
    if name == "water":
        # Water drop
        d.polygon([(8, 3), (5, 8), (8, 12), (11, 8)], fill=BLAU_ASS, outline=BLACK)
        d.point((7, 7), (0x8A, 0xBC, 0xE0, 255))  # highlight
        # Splash lines
        d.point((4, 10), BLAU_ASS)
        d.point((12, 10), BLAU_ASS)
    elif name == "lamp":
        # Lamp/sun = heat
        d.ellipse((5, 5, 11, 11), fill=LAMPE, outline=BLACK)
        # Rays
        for rx, ry in [(8, 2), (3, 5), (13, 5), (3, 11), (13, 11), (8, 13)]:
            d.point((rx, ry), LAMPE)
    elif name == "gravel":
        # Scattered pebbles
        d.ellipse((3, 8, 6, 11), fill=KIES_HI, outline=KIES)
        d.ellipse((7, 5, 10, 8), fill=KIES, outline=BLACK)
        d.ellipse((10, 9, 13, 12), fill=KIES_HI, outline=BLACK)
        d.point((5, 5), KIES)
    elif name == "crumbs":
        # Food crumbs
        d.ellipse((4, 7, 8, 11), fill=PAPPE, outline=BLACK)
        d.ellipse((8, 5, 12, 9), fill=PAPPE_D, outline=BLACK)
        d.point((6, 8), (0xE4, 0xB8, 0x80, 255))  # crumb highlight
        d.point((10, 11), PAPPE)
    else:
        # Bird shadow (overhead threat)
        d.polygon([(8, 4), (3, 9), (6, 8), (8, 12), (10, 8), (13, 9)],
                  fill=SCHATTEN, outline=BLACK)
    return im


def gen_race() -> None:
    save(race_event("water"), "race", "event_water.png")
    save(race_event("lamp"), "race", "event_lamp_beam.png")
    save(race_event("gravel"), "race", "event_gravel.png")
    save(race_event("crumbs"), "race", "event_crumbs.png")
    save(race_event("bird"), "race", "event_bird_shadow.png")


# --- Effects 8x8 ---


def effect(name: str) -> Image.Image:
    """Effect sprites: bright, color-coded, reduced detail, 8x8."""
    im = new_img(8, 8)
    d = ImageDraw.Draw(im)
    if name == "water_spray":
        # Blue spray particles
        d.point((1, 4), BLAU_ASS)
        d.point((3, 2), WEISS_HI)
        d.point((5, 5), BLAU_ASS)
        d.point((2, 6), (0x8A, 0xBC, 0xE0, 200))
        d.point((6, 3), BLAU_ASS)
        d.point((4, 1), WEISS_HI)
    elif name == "speed_boost":
        # Yellow-orange speed arrow
        d.polygon([(1, 4), (5, 1), (5, 3), (7, 3), (7, 5), (5, 5), (5, 7)],
                  fill=LAMPE, outline=BLACK)
    elif name == "collision":
        # Star burst (impact flash)
        d.point((4, 4), WEISS_HI)
        d.point((3, 3), LAMPE)
        d.point((5, 3), LAMPE)
        d.point((3, 5), LAMPE)
        d.point((5, 5), LAMPE)
        d.point((4, 2), RED)
        d.point((4, 6), RED)
        d.point((2, 4), RED)
        d.point((6, 4), RED)
    else:
        # Victory firework: multicolor burst
        d.point((4, 4), WEISS_HI)
        d.point((2, 2), RED)
        d.point((6, 2), LAMPE)
        d.point((2, 6), MOOS_HI)
        d.point((6, 6), BLAU_ASS)
        d.point((4, 1), LAMPE)
        d.point((1, 4), RED)
        d.point((7, 4), MOOS_HI)
        d.point((4, 7), BLAU_ASS)
    return im


def gen_effects() -> None:
    save(effect("water_spray"), "effects", "water_spray.png")
    save(effect("speed_boost"), "effects", "speed_boost.png")
    save(effect("collision"), "effects", "collision.png")
    save(effect("firework"), "effects", "victory_firework.png")


# --- Backgrounds (kachelbar) ---


def bg_terrarium() -> Image.Image:
    """Terrarium glass wall: dark gradient with condensation droplets and moss traces."""
    im = new_img(64, 64)
    px = im.load()
    # Base: subtle vertical gradient with noise for glass depth
    for y in range(64):
        for x in range(64):
            # Pseudo-random noise based on position (tileable via modulo)
            n = ((x * 7 + y * 13) ^ (x * y)) % 16
            gy = y / 64.0  # vertical gradient: darker at top, slightly lighter at bottom
            r = int(TERRA[0] + gy * 12 + n * 0.4)
            g = int(TERRA[1] + gy * 14 + n * 0.5)
            b = int(TERRA[2] + gy * 16 + n * 0.6)
            px[x, y] = (min(r, 255), min(g, 255), min(b, 255), 255)
    d = ImageDraw.Draw(im)
    # Vertical glass panel edges (subtle seams)
    for sx in (16, 48):
        for y in range(64):
            if (y + sx) % 4 != 0:
                px[sx, y] = (TERRA_HI[0] - 8, TERRA_HI[1] - 8, TERRA_HI[2] - 6, 255)
    # Condensation droplets: small water beads at various positions
    COND = (0x5A, 0x7A, 0x8A, 180)
    COND_HI = (0x8A, 0xAA, 0xBB, 140)
    drops = [
        (8, 12), (22, 8), (40, 18), (55, 10), (14, 38), (36, 42),
        (50, 35), (6, 52), (28, 55), (44, 50), (60, 28), (30, 22),
    ]
    for dx, dy in drops:
        # Each drop: 2-3px tall teardrop
        d.point((dx, dy), COND_HI)
        d.point((dx, dy + 1), COND)
        if (dx + dy) % 3 == 0:
            d.point((dx, dy + 2), COND)
    # Condensation trails (water running down)
    trails = [(10, 14, 24), (38, 20, 30), (52, 12, 22), (26, 24, 38)]
    for tx, ty_start, ty_end in trails:
        for ty in range(ty_start, ty_end):
            if (ty + tx) % 3 == 0:
                px[tx, ty] = (COND[0], COND[1], COND[2], 120)
    # Moss patches on lower glass (small green clusters)
    MOSS_GLASS = (0x3A, 0x5C, 0x42, 200)
    MOSS_HI_GL = (0x4A, 0x6C, 0x50, 180)
    moss_spots = [(4, 56), (18, 58), (34, 60), (50, 57), (12, 62), (42, 61)]
    for mx, my in moss_spots:
        d.point((mx, my), MOSS_GLASS)
        d.point((mx + 1, my), MOSS_HI_GL)
        if my < 62:
            d.point((mx, my + 1), MOSS_GLASS)
    # Faint glass reflections (diagonal highlights)
    REFL = (0x4D, 0x5F, 0x6A, 60)
    for i in range(0, 64, 12):
        for j in range(min(8, 64 - i)):
            rx, ry = (i + j) % 64, (4 + j) % 64
            px[rx, ry] = (
                min(px[rx, ry][0] + 12, 255),
                min(px[rx, ry][1] + 14, 255),
                min(px[rx, ry][2] + 18, 255),
                255,
            )
    return im


def bg_crowd() -> Image.Image:
    """Crowd of tiny isopod spectators on wooden bleachers."""
    im = new_img(64, 64)
    d = ImageDraw.Draw(im)
    # Wooden bleacher background
    WOOD = (0x5A, 0x46, 0x38, 255)
    WOOD_D = (0x48, 0x38, 0x2C, 255)
    WOOD_HI = (0x6A, 0x56, 0x44, 255)
    d.rectangle((0, 0, 63, 63), fill=WOOD)
    # Horizontal bleacher planks
    for py in (0, 16, 32, 48):
        d.line([(0, py), (63, py)], fill=WOOD_D, width=1)
        d.line([(0, py + 1), (63, py + 1)], fill=WOOD_HI, width=1)
        # Wood grain
        for gx in range(0, 64, 8):
            d.point((gx + (py % 5), py + 6), WOOD_D)
            d.point((gx + 3 + (py % 3), py + 10), WOOD_D)
    # Isopod spectators: tiny 4x3 blobs with antennae
    CROWD_COLORS = [
        (0x6A, 0x9C, 0xC8, 230),  # blue
        (0x4A, 0x7C, 0x59, 230),  # green/moss
        (0x8B, 0x73, 0x55, 230),  # brown/cork
        (0x7A, 0x5E, 0x9A, 230),  # purple
        (0x9A, 0xA0, 0xA8, 230),  # grey/metal
        (0x6B, 0x7A, 0x8F, 230),  # slate
    ]
    # Place spectators on each bleacher row
    spectators = [
        # Row 1 (y~4)
        (3, 4), (10, 5), (18, 4), (25, 6), (33, 4), (40, 5), (48, 4), (56, 5),
        # Row 2 (y~20)
        (5, 20), (14, 21), (22, 20), (30, 22), (38, 20), (46, 21), (55, 20),
        # Row 3 (y~36)
        (2, 36), (11, 37), (19, 36), (27, 38), (35, 36), (43, 37), (51, 36), (59, 37),
        # Row 4 (y~52)
        (6, 52), (15, 53), (23, 52), (31, 54), (39, 52), (47, 53), (57, 52),
    ]
    for i, (sx, sy) in enumerate(spectators):
        col = CROWD_COLORS[i % len(CROWD_COLORS)]
        col_d = (max(col[0] - 30, 0), max(col[1] - 30, 0), max(col[2] - 30, 0), col[3])
        # Body: oval 4x3
        d.ellipse((sx, sy + 1, sx + 4, sy + 3), fill=col, outline=BLACK)
        # Segment line
        d.point((sx + 2, sy + 2), col_d)
        # Antennae
        d.point((sx + 1, sy), BLACK)
        d.point((sx + 3, sy), BLACK)
        # Occasional cheering pose (raised antenna)
        if i % 4 == 0 and sy > 1:
            d.point((sx + 2, sy - 1), col)
    return im


def gen_backgrounds() -> None:
    save(bg_terrarium(), "backgrounds", "terrarium_wall.png")
    save(bg_crowd(), "backgrounds", "crowd_bg.png")


def main() -> None:
    OUT.mkdir(parents=True, exist_ok=True)
    gen_assels()
    gen_assel_master_sheets()
    gen_traits()
    gen_tracks()
    gen_ui()
    gen_race()
    gen_effects()
    gen_backgrounds()
    count = sum(1 for _ in OUT.rglob("*.png"))
    print(f"OK: {count} PNGs nach {OUT}")


if __name__ == "__main__":
    main()
