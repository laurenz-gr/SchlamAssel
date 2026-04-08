# Layout & Overflow Fixes

## Zielauflösungen

- **Primär**: 1280×720 (Windowed-Standard).
- **Sekundär**: 1920×1080 Vollbild; 1366×768 Laptop.

## Regeln

1. **Buttons**: `clip_contents` prüfen; Text mit `clip_text` oder `autowrap` — keine abgeschnittenen Umlaute.
2. **Karten**: Mindestbreite pro Shop-Karte ≥ 200px bei 3-Spalten-Layout; unterhalb → `HBox` auf vertikalen Stack umschalten (Breakpoint im Code oder `minimum_size` + `wrap`).
3. **Deutsch**: Längere zusammengesetzte Wörter — `Label`/`RichTextLabel` mit `autowrap_mode = 3`, ausreichend `size_flags_horizontal = fill`.
4. **HeaderBar**: Drei Labels in einer Zeile — bei schmalen Fenstern umbrechen (`WrapBox` fehlt in Godot 4 Core → zwei Zeilen: Titel oben, Meta unten **ohne** Überlappung).

## Bekannte Risiko-Stellen

- `shop_screen.gd`: lange `offer.localized_description()` in einem Label.
- `header_bar.tscn`: `Title` + `BudgetLabel` + `RaceLabel` — bei langen Übersetzungen von `UI_SCREEN_*` Quetschung.
- `pre_race_screen`: drei Spalten mit `custom_minimum_size` auf Mittelspalte — kleine Viewports: horizontaler Overflow → siehe `screen_composition_rework.md` (max. 2 Spalten).

## Tests (manuell)

- Sprache DE/EN wechseln auf jedem der drei Kern-Screens.
- Fenster schmal ziehen bis 960px Breite — kein überlappendes UI.

## Technik

- `ProjectSettings` → Display → Window → Stretch Mode beachten; `UiScaleRoot` konsistent mit Theme-Font-Größen.
