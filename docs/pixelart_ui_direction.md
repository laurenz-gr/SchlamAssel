# Pixelart UI Direction

## Stil-Anker

- **Spielwelt**: Feuchtes Terrarium, Wettbüro-Charme, Assel-Sprites (24×24 Referenz laut `ui-pixel-art-and-production.md`).
- **UI darf nicht „vektorig“ dominieren**: Reine `StyleBoxFlat` mit großen Radien wirken modern; Ziel ist entweder **kleinere Radien + harte Kanten** oder **Ninepatch-Bitmap-Panels**.

## Farbe & Kontrast

- Behalten: dunkles Blaugrün als Basis, **Gold/Gelb** (`0.95, 0.77, 0.19`) für Hover/Selection.
- Ergänzen: **1** zusätzliche Akzentfarbe für „Rarity“ (z. B. violett selten) — sparsam.

## Raster & Skalierung

- UI-Icons: 16×16 oder 24×24, einheitlich pro Screen.
- `UiScaleRoot`: Prüfen, ob ganzzahlige Skalierung UI-Blur vermeidet (keine halben Pixel auf Bitmap-Fonts).

## Texturen vs. Flächen

| Element | Richtung |
|---------|----------|
| Primär-Button | Bitmap- oder Subpixel-sauberes Flat + harter Rand |
| Panel | Ninepatch mit sichtbarer „Kante“ (Holz/Kork) statt generischem Gray |
| Karten | Pro Rarity unterschiedliche **Kantenfarbe** oder **Corner-Ornament** (4px) |

## Anti-Patterns

- Vier gleiche `PanelCard`-Flächen in einer Reihe ohne Silhouetten-Unterschied.
- Zu glatte Sans-Schriften über Pixel-Sprites (bricht Kohärenz).
- Zu viele abgerundete 8–10px-Ecken — wirkt „Bootstrap“, nicht „Arcade“.

## Referenz im Repo

- `docs/superpowers/specs/ui-pixel-art-and-production.md`
- Backdrop: `godot/ui/gui_manager.tscn` → `crowd_bg.png` + Dim — gut als **Atmosphäre**; UI muss davon optisch getrennt bleiben (Lesbarkeit).
