# Typography Rework

## Ist-Zustand (kurz)

- `UiTypography` (`godot/ui/theme/typography.gd`): nur numerische Konstanten (`SIZE_BODY`, `SIZE_TITLE`, …), **keine** Font-Resources.
- Theme-Defaults (`game_ui_theme.tres`): Label/Button ~16–17px — wirkt wie **generische UI-Sans**.
- Einzelne Overrides: Title Screen 42px — skaliert, aber nicht „Pixel-UI“.

## Ziel

- **Primäre UI-Schrift**: Bitmap oder **pixelgehintetes** TrueType mit klaren Stufen, passend zu Assel-Sprites.
- **Lesbarkeit**: DE/EN — Zeilenlänge und Silbentrennung beachten (`autowrap`, keine zu kleine Caption für lange Wörter).

## Hierarchie (semantisch)

| Stufe | Verwendung | Größe (Richtwert 720p, 1× Scale) |
|-------|------------|----------------------------------|
| Display / Titel | Screen-Titel, Logo-Zeile | 28–36 px (Bitmap) bzw. 32–40 (TTF mit Hinting) |
| Sektion | Kartenüberschriften, Spaltenköpfe | 18–22 px |
| Body | Fließtext, Beschreibungen | 14–16 px |
| Meta / Label | Budget, Rennindex, Tooltips | 12–14 px |
| Button | Primär/Sekundär | 15–17 px, **Allcaps nur sparsam** |

## Zeilenabstand

- Body: 1.15–1.25 (bei Bitmap-Fonts oft feste Zeilenhöhe in px).
- DE: etwas mehr vertikaler Luft bei langen Komposita — Panel-Margins nicht knapper werden lassen.

## Hybrid-Strategie (empfohlen)

- **Alle Spiel-UI-Überschriften und Buttons**: Pixel-Font.
- **Lange Lore-/Beschreibungstexte** (falls unvermeidbar): optional zweite, etwas glattere **nur für RichText-Fließtext** — gleiche x-Höhe wie Body, sonst wirkt der Screen „zweisprachig im Design“.

Details zu Font-Auswahl: `docs/font_pairing_and_rules.md`.

## Godot-Umsetzung

- `Theme` mit `default_font` + Overrides für `Button`, `Label`, `RichTextLabel` (`normal_font` / BBCode).
- `subpixel_positioning` für Bitmap-Fonts prüfen (oft aus).
