# Box Reduction Strategy („Slop-Boxen“)

## Diagnose

- `PanelCard` / `PanelContainer` wird für fast jeden Inhalt genutzt: Header, Track, Roster, Odds, Shop-Karten — **gleiche Silhouette** → Template-Optik.

## Wann Panel nötig ist

- **Gruppierung** von interaktiven Controls (Formular, Einstellungen).
- **Lesbare** Abgrenzung bei **kontrastarmem** Hintergrund (Text direkt auf `crowd_bg` vermeiden).

## Wann kein Panel

- **Einzelne Zeile** Meta („Rennen 2/3“) → Text + dezentes Trennzeichen oder Chip.
- **Tags** → `HBox` mit Badge-Style, kein umgebender Kasten.
- **Titel** → freistehend mit Schatten/Outline, nicht in Box.

## Alternativen

| Statt | Nutzen |
|-------|--------|
| 3 kleine Panels | 1 **breites** Panel mit interner Spalte |
| Panel um Odds | **Streifen**-Hintergrund (nur horizontal) oder große Ziffern ohne Vollrahmen |
| Panel um Header | **kein** äußerer Container — Titel links, Chips rechts auf einer Zeile |

## Chips / Badges

- Budget, Rennindex, Rarity: **Badge**-StyleBox (klein, 4–6 px Radius oder pixelig eckig).

## Zusammenführen

- **HeaderBar**: Budget + Rennen in **eine** kompakte Zeile **ohne** umschließendes Panel — oder Titel ohne Box, Zahlen als Chips rechts.

Siehe auch: `docs/panel_hierarchy_and_box_usage.md`.
