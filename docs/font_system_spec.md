# Font System Spec (verbindlich)

## Font A — Identität (Pflicht)

**Rolle**: Titel, Buttons, Kartenköpfe, Menülabels, Badges, kurze UI-Strings (&lt; ~80 Zeichen).

**Typ**: **Pixel- oder pixelnahe** UI-Schrift (Bitmap `.fnt` oder TTF mit `font_size` im festen Raster, keine Haarstrich-Sans).

**Begründung**: Stellt visuelle Linie zu Assel-Sprites und Umgebungs-Pixelart her; kurze Texte dürfen stärker stilisiert sein.

**Import**: Nach `res://assets/fonts/` (neu anzulegen), **nicht** Addons (`gut/fonts` nur für Tests).

## Font B — Lesen (optional, Hybrid)

**Rolle**: Längere Beschreibungen, „Warum“-Absätze, optional Tooltip-Fließtext.

**Typ**: **Eine** serifenlose oder leicht serifige Leseschrift mit guter DE-Lesbarkeit — **nur** wenn Font A bei 14–15px für Fließtext müde wirkt.

**Hybrid-Regel**: Font B muss **warm** und **etwas gedämpft** wirken (kein „Inter/Roboto“-Look); gleiche **x-Höhe** wie Font A im Body möglichst angleichen.

**Wenn kein Font B**: Font A + größere `font_size` (max. +2px) und mehr `line_spacing` für Fließtext — bevorzugt, wenn ein Font reicht.

## Anzahl Fonts

- **Minimum**: nur Font A.
- **Maximum**: **2** (A + B).

## Größen pro Rolle (720p, 1× UI-Scale)

| Rolle | px | Line height (px) | Tracking |
|-------|-----|------------------|----------|
| Display / Screen-Titel | 28–32 | +32–36 Zeile | 0 bis +0.5px (Bitmap) |
| Sektion / Kartenkopf | 18–20 | +22–24 | 0 |
| UI-Body / Button | 15–17 | +20–22 | 0 |
| Meta / Caption | 12–14 | +16–18 | 0 |
| Reading / Fließ (Font B) | 14–16 | +22–24 | 0 |

## Outline / Shadow

- **Text auf busy Background** (Crowd-BG, halbtransparent): **Pflicht** — Outline 1px dunkel **oder** leichter Drop-Shadow (1–2px) **oder** halbopaker Text-Träger.
- **Panel-Innen**: meist kein Outline nötig bei ausreichend Kontrast (`TEXT_PRIMARY` auf `BG_ELEVATED`).

## Umsetzung in Godot

- `UiFontRoles` (`res://ui/theme/font_roles.tres`) hält Referenzen; `ThemeManager` oder Setup-Scene setzt `Theme.default_font` / Overrides.
- **Nicht** die glatte Godot-Default-UI-Schrift für sichtbare Spiel-UI belassen.

---

## Wahl (projektintern, bis Assets liegen)

**Platzhalter**: Keine TTF im Repo-`assets/` — **siehe `docs/pixel_ui_asset_needs.md`**: eine OFL-Pixel-UI-Schrift importieren und `font_roles` zuweisen.

**Begründung Kurzfassung**: Ohne Font A wirkt jedes Panel-Redesign noch wie Template; Font A ist **High impact / low cost** nach dem ersten Import.
