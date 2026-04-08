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


def _antenna(draw: ImageDraw.ImageDraw, x0: int, y0: int, dx: int, shiny: bool) -> None:
    c = LAMPE if shiny else SCHATTEN
    draw.line([(x0, y0), (x0 + dx, y0 - 3)], fill=BLACK, width=2)
    draw.line([(x0 + 1, y0), (x0 + 1 + dx, y0 - 3)], fill=c, width=1)


def sprite_moosblitz(frame: int) -> Image.Image:
    im = new_img(24, 24)
    d = ImageDraw.Draw(im)
    ox = (frame % 2) * 1
    bob = (frame % 3) - 1
    cx, cy = 12 + ox, 13 + bob
    thick_outline_ellipse(d, (cx - 8, cy - 5, cx + 8, cy + 6), MOOS)
    d.ellipse((cx - 5, cy - 3, cx + 2, cy + 1), fill=MOOS_HI)
    _antenna(d, cx - 7 + frame, cy - 6, -1 + frame, True)
    _antenna(d, cx + 5 - frame, cy - 5, 1, True)
    return im


def sprite_kork_karl(frame: int) -> Image.Image:
    im = new_img(24, 24)
    dr = ImageDraw.Draw(im)
    ox = frame
    cx, cy = 12, 14
    # schwerer Panzer: breiter Körper
    thick_outline_roundrect(dr, (4 + ox, 8, 20 + ox, 19), KORK, 4)
    dr.rectangle((6 + ox, 10, 11 + ox, 17), fill=KORK_D)
    dr.rectangle((14 + ox, 11, 18 + ox, 16), fill=KORK_D)
    _antenna(dr, 7 + ox, 8, 0, False)
    _antenna(dr, 16 + ox, 8, 0, False)
    return im


def sprite_kies_kaethe(frame: int) -> Image.Image:
    im = new_img(24, 24)
    d = ImageDraw.Draw(im)
    wobble = 1 if frame == 1 else -1 if frame == 2 else 0
    cx, cy = 12 + wobble, 13
    thick_outline_ellipse(d, (cx - 7, cy - 5, cx + 7, cy + 5), KIES)
    # steinige Brocken
    for bx, by in [(-4, 0), (2, -2), (4, 2), (-2, 3)]:
        d.rectangle((cx + bx, cy + by, cx + bx + 2, cy + by + 2), fill=KIES_HI, outline=BLACK)
    _antenna(d, cx - 6, cy - 6, 0, False)
    _antenna(d, cx + 4, cy - 6, 0, False)
    return im


def sprite_kugelmax(frame: int) -> Image.Image:
    im = new_img(24, 24)
    d = ImageDraw.Draw(im)
    # roll: Kreis minimal deformiert
    squash = frame * 0
    r = 8 - (1 if frame == 2 else 0)
    cx, cy = 12, 12 + (1 if frame == 1 else 0)
    thick_outline_ellipse(d, (cx - r, cy - r, cx + r, cy + r), METALL)
    d.arc((cx - r + 2, cy - r + 2, cx + r - 2, cy + r - 2), start=200, end=320, fill=METALL_HI, width=2)
    d.point((cx - 2, cy - 3), METALL_HI)
    return im


def sprite_schwarm_susi(frame: int) -> Image.Image:
    im = new_img(24, 24)
    d = ImageDraw.Draw(im)
    lean = frame - 1
    cx, cy = 12 + lean, 13
    # schlank
    thick_outline_ellipse(d, (cx - 5, cy - 6, cx + 6, cy + 5), BLAU_ASS)
    d.ellipse((cx - 3, cy - 4, cx + 3, cy + 1), fill=BLAU_ASS_D)
    # lange Antennen
    d.line([(cx - 5, cy - 7), (cx - 8 - frame, cy - 11)], fill=BLACK, width=2)
    d.line([(cx + 4, cy - 7), (cx + 7 + frame, cy - 12)], fill=BLACK, width=2)
    d.line([(cx - 4, cy - 7), (cx - 7 - frame, cy - 10)], fill=BLAU_ASS_D, width=1)
    d.line([(cx + 3, cy - 7), (cx + 6 + frame, cy - 11)], fill=BLAU_ASS_D, width=1)
    return im


def sprite_troepfel_toni(frame: int) -> Image.Image:
    im = new_img(24, 24)
    d = ImageDraw.Draw(im)
    drip = frame
    # tropfenförmig
    pts = [
        (12, 4 + drip),
        (6, 14 + drip // 2),
        (12, 20),
        (18, 14 + drip // 2),
    ]
    d.polygon(pts, fill=FEUCHT, outline=BLACK, width=2)
    d.line([(12, 8), (12, 16)], fill=FEUCHT_D, width=1)
    d.ellipse((9, 14, 15, 19), fill=FEUCHT_D, outline=BLACK)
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
    im = new_img(16, 16)
    d = ImageDraw.Draw(im)
    if kind == "mooslaeufer":
        d.polygon([(8, 2), (3, 13), (13, 13)], fill=MOOS, outline=BLACK, width=2)
        d.line([(8, 5), (8, 10)], fill=MOOS_HI, width=1)
    elif kind == "einroller":
        thick_outline_ellipse(d, (3, 3, 13, 13), METALL)
        d.arc((5, 5, 11, 11), 0, 270, fill=BLACK, width=1)
    elif kind == "tunnelblick":
        thick_outline_ellipse(d, (2, 2, 14, 14), SCHATTEN)
        thick_outline_ellipse(d, (5, 5, 11, 11), TERRA)
    elif kind == "pulkgeist":
        for x in (4, 8, 12):
            d.line([(x, 12), (x, 4)], fill=BLACK, width=2)
            d.line([(x, 11), (x, 5)], fill=BLAU_ASS, width=1)
    elif kind == "lampenpanik":
        thick_outline_ellipse(d, (5, 3, 11, 9), LAMPE)
        d.line([(8, 10), (8, 13)], fill=BLACK, width=2)
    elif kind == "restefresser":
        d.rectangle((3, 8, 6, 11), fill=PAPPE, outline=BLACK, width=2)
        d.rectangle((8, 6, 11, 10), fill=PAPPE_D, outline=BLACK, width=2)
        d.point((13, 12), BLACK)
    elif kind == "sprintreflex":
        d.polygon([(3, 9), (10, 3), (10, 7), (13, 7), (6, 14), (6, 9)], fill=LAMPE, outline=BLACK, width=2)
    elif kind == "feuchtigkeitsfan":
        thick_outline_ellipse(d, (5, 4, 11, 12), FEUCHT)
        d.line([(8, 6), (8, 10)], fill=WEISS_HI, width=1)
    elif kind == "korkpanzer":
        thick_outline_roundrect(d, (2, 4, 14, 13), KORK, 2)
        d.line([(4, 6), (12, 10)], fill=KORK_D, width=1)
    elif kind == "stressresistenz":
        d.line([(2, 10), (4, 8), (7, 11), (10, 5), (14, 9)], fill=RED, width=2)
        thick_outline_ellipse(d, (11, 2, 15, 6), BLACK)
    else:
        d.rectangle((2, 2, 14, 14), outline=BLACK, width=2)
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
    im = new_img(32, 32)
    d = ImageDraw.Draw(im)
    thick_outline_roundrect(d, (0, 0, 31, 31), MOOS, 6)
    for i in range(4):
        d.ellipse((4 + i * 6, 6, 8 + i * 6, 10), fill=MOOS_HI, outline=BLACK)
    tile_noise(im, MOOS_HI, 40, 1)
    d.ellipse((22, 22, 26, 26), fill=BLAU_ASS, outline=BLACK)
    return im


def track_cork_spiral() -> Image.Image:
    im = new_img(32, 32)
    d = ImageDraw.Draw(im)
    thick_outline_roundrect(d, (0, 0, 31, 31), KORK, 5)
    for a in range(0, 360, 45):
        d.arc((4, 4, 28, 28), start=a, end=a + 30, fill=KORK_D, width=2)
    tile_noise(im, KORK_D, 35, 2)
    return im


def track_gravel_channel() -> Image.Image:
    im = new_img(32, 32)
    d = ImageDraw.Draw(im)
    d.rectangle((0, 0, 31, 31), fill=KIES, outline=BLACK, width=2)
    for i in range(12):
        x = (i * 7) % 28 + 2
        y = (i * 5) % 28 + 2
        d.rectangle((x, y, x + 2, y + 2), fill=KIES_HI, outline=BLACK)
    return im


def track_cardboard() -> Image.Image:
    im = new_img(32, 32)
    d = ImageDraw.Draw(im)
    d.rectangle((0, 0, 31, 31), fill=PAPPE, outline=BLACK, width=2)
    d.line([(0, 10), (31, 10)], fill=PAPPE_D, width=1)
    d.line([(16, 0), (16, 31)], fill=SCHATTEN, width=1)
    d.rectangle((20, 4, 28, 8), fill=KORK_D, outline=BLACK)
    return im


def track_lamp() -> Image.Image:
    im = new_img(32, 32)
    d = ImageDraw.Draw(im)
    d.rectangle((0, 0, 31, 31), fill=KORK_D, outline=BLACK, width=2)
    for x in range(2, 30, 6):
        d.line([(x, 2), (x + 2, 30)], fill=SCHATTEN, width=2)
    d.rectangle((10, 4, 22, 10), fill=LAMPE, outline=BLACK, width=2)
    d.polygon([(16, 12), (10, 22), (22, 22)], fill=SCHATTEN, outline=BLACK, width=2)
    return im


def gen_tracks() -> None:
    save(track_moss_oval(), "tracks", "moss_oval_tile.png")
    save(track_cork_spiral(), "tracks", "cork_spiral_tile.png")
    save(track_gravel_channel(), "tracks", "gravel_channel_tile.png")
    save(track_cardboard(), "tracks", "cardboard_sprint_tile.png")
    save(track_lamp(), "tracks", "lamp_track_tile.png")


# --- UI ---


def ui_bet_button(kind: str) -> Image.Image:
    im = new_img(32, 32)
    d = ImageDraw.Draw(im)
    if kind == "sieg":
        bg, icon = GRUEN_BTN, LAMPE
    elif kind == "platz":
        bg, icon = GRAU_BTN, WEISS_HI
    else:
        bg, icon = RED, BLACK
    thick_outline_roundrect(d, (2, 2, 30, 30), bg, 6)
    if kind == "sieg":
        d.polygon([(16, 8), (10, 22), (22, 22)], fill=icon, outline=BLACK, width=2)
    elif kind == "platz":
        thick_outline_roundrect(d, (10, 10, 22, 14), icon, 2)
        d.rectangle((12, 16, 20, 18), fill=BLACK)
    else:
        d.line([(10, 10), (22, 22)], fill=WEISS_HI, width=3)
        d.line([(22, 10), (10, 22)], fill=WEISS_HI, width=3)
    return im


def upgrade_card_bg(idx: int) -> Image.Image:
    im = new_img(128, 128)
    d = ImageDraw.Draw(im)
    palettes = [
        (MOOS, MOOS_HI),
        (FEUCHT, FEUCHT_D),
        (PAPPE, PAPPE_D),
        (KORK, KORK_D),
        (KIES, KIES_HI),
        (BLAU_ASS, BLAU_ASS_D),
    ]
    a, b = palettes[idx % 6]
    d.rectangle((0, 0, 127, 127), fill=a, outline=BLACK, width=4)
    for i in range(0, 128, 16):
        d.line([(i, 0), (i, 127)], fill=b, width=1)
    thick_outline_roundrect(d, (8, 8, 119, 119), b, 10)
    return im


def ui_stall_panel() -> Image.Image:
    im = new_img(128, 128)
    d = ImageDraw.Draw(im)
    d.rectangle((0, 0, 127, 127), fill=TERRA, outline=BLACK, width=4)
    for y in range(12, 120, 10):
        d.line([(8, y), (119, y)], fill=KORK_D, width=2)
    thick_outline_roundrect(d, (16, 16, 111, 100), SCHATTEN, 4)
    d.rectangle((20, 20, 107, 96), fill=FEUCHT_D, outline=BLACK, width=2)
    return im


def ui_odds_panel() -> Image.Image:
    im = new_img(128, 128)
    d = ImageDraw.Draw(im)
    d.rectangle((0, 0, 127, 127), fill=KORK_D, outline=BLACK, width=4)
    d.rectangle((10, 10, 117, 117), fill=KORK, outline=BLACK, width=2)
    d.line([(12, 20), (115, 20)], fill=BLACK, width=2)
    for i in range(6):
        y = 30 + i * 14
        d.line([(20, y), (100, y)], fill=SCHATTEN, width=1)
    d.rectangle((88, 24, 118, 110), fill=PAPPE_D, outline=BLACK, width=2)
    return im


def relic_icon(kind: str) -> Image.Image:
    im = new_img(32, 32)
    d = ImageDraw.Draw(im)
    if kind == "moss":
        thick_outline_roundrect(d, (4, 8, 28, 26), MOOS, 6)
        for x in (8, 16, 22):
            d.line([(x, 6), (x, 12)], fill=MOOS_HI, width=2)
    elif kind == "mist":
        thick_outline_roundrect(d, (6, 6, 26, 26), METALL, 4)
        for i in range(5):
            d.ellipse((8 + i * 3, 10 + i, 12 + i * 3, 18 + i), outline=FEUCHT, width=1)
    else:
        thick_outline_ellipse(d, (6, 8, 26, 24), KIES_HI)
        d.point((14, 14), LAMPE)
        d.point((18, 16), LAMPE)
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
    im = new_img(16, 16)
    d = ImageDraw.Draw(im)
    if name == "water":
        thick_outline_ellipse(d, (4, 3, 12, 12), BLAU_ASS, outline=BLACK, width=2)
    elif name == "lamp":
        d.polygon([(8, 2), (4, 14), (12, 14)], fill=LAMPE, outline=BLACK, width=2)
    elif name == "gravel":
        for x, y in [(2, 10), (6, 8), (10, 11), (12, 6)]:
            d.rectangle((x, y, x + 2, y + 2), fill=KIES_HI, outline=BLACK)
    elif name == "crumbs":
        d.ellipse((3, 9, 7, 12), fill=PAPPE, outline=BLACK)
        d.ellipse((8, 7, 12, 10), fill=PAPPE_D, outline=BLACK)
    else:
        d.ellipse((2, 2, 14, 8), fill=SCHATTEN, outline=BLACK)
    return im


def gen_race() -> None:
    save(race_event("water"), "race", "event_water.png")
    save(race_event("lamp"), "race", "event_lamp_beam.png")
    save(race_event("gravel"), "race", "event_gravel.png")
    save(race_event("crumbs"), "race", "event_crumbs.png")
    save(race_event("bird"), "race", "event_bird_shadow.png")


# --- Effects 8x8 ---


def effect(name: str) -> Image.Image:
    im = new_img(8, 8)
    d = ImageDraw.Draw(im)
    if name == "water_spray":
        d.point((2, 5), BLAU_ASS)
        d.point((4, 3), WEISS_HI)
        d.point((6, 6), BLAU_ASS)
    elif name == "speed_boost":
        d.polygon([(1, 4), (6, 2), (6, 6)], fill=LAMPE, outline=BLACK)
    elif name == "collision":
        d.point((3, 3), LAMPE)
        d.point((5, 4), LAMPE)
        d.point((4, 5), WEISS_HI)
    else:
        d.point((2, 6), RED)
        d.point((5, 3), LAMPE)
        d.point((6, 6), MOOS_HI)
    return im


def gen_effects() -> None:
    save(effect("water_spray"), "effects", "water_spray.png")
    save(effect("speed_boost"), "effects", "speed_boost.png")
    save(effect("collision"), "effects", "collision.png")
    save(effect("firework"), "effects", "victory_firework.png")


# --- Backgrounds (kachelbar) ---


def bg_terrarium() -> Image.Image:
    im = new_img(64, 64)
    px = im.load()
    for y in range(64):
        for x in range(64):
            v = (x * 3 + y * 5) % 20
            c = TERRA[0] + v // 4, TERRA[1] + v // 6, TERRA[2] + v // 8, 255
            px[x, y] = c
    d = ImageDraw.Draw(im)
    for i in range(8):
        d.line([(i * 8, 0), (i * 8, 63)], fill=TERRA_HI, width=1)
    return im


def bg_crowd() -> Image.Image:
    im = new_img(64, 64)
    d = ImageDraw.Draw(im)
    d.rectangle((0, 0, 63, 63), fill=SCHATTEN)
    s = 7
    for i in range(40):
        x = (i * 17 + s) % 60 + 2
        y = (i * 13 + s * 3) % 55 + 2
        c = (80 + (i % 5) * 8, 70 + (i % 4) * 6, 90, 200)
        d.ellipse((x, y, x + 4, y + 5), fill=c, outline=BLACK)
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
