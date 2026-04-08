# UI Visual Direction (Rework)

## Zielbild

Eine **warme, spielerische Terrarium-/Wettbüro-Ästhetik**, die zur Mid-Res-Pixelart der Assels und der Strecken passt — nicht „Admin-Dashboard mit abgerundeten Karten“.

## Leitprinzipien

1. **Pixelart-kompatibel**: Raster-saubere Kanten wo möglich; Theme-`corner_radius` kritisch prüfen oder durch Ninepatch-Sprites ersetzen; `texture_filter = 0` für UI-Bitmaps.
2. **Eine Hero-Fläche pro Screen**: Der Rest ist sekundär (Chips, eine Zeile Meta, Footer).
3. **Warm + charmant**: Gold-/Moos-Akzente (bereits in Hover-Border) als **Signalfarbe**, nicht als Vollflächen-Noise.
4. **Weniger identische Container**: Nicht jede Info braucht dieselbe `PanelCard`-Silhouette.

## Was weg soll

- Gleichförmige dunkelgraue Blöcke ohne inhaltliche Gewichtung.
- Sichtbare „System-Tabellen“ (alles in einem `RichTextLabel` mit Scroll).
- Budget/Rennen/Metazeilen als **erste** Leserichtung auf jedem Screen.

## Was hin soll

- **Identität**: Titel-/Logo-Zeile, optionale Illustration (Stall, Terrarium, Assel-Silhouette), subtile Parallax oder Loop-Animation.
- **Materialität**: Siehe `docs/superpowers/specs/ui-pixel-art-and-production.md` — Kork/Moos/Papier als **Slice-Assets**, nicht nur `StyleBoxFlat`.
- **Hierarchie**: Typografie-Stufen (siehe `docs/typography_rework.md`, `docs/font_pairing_and_rules.md`).

## Abgrenzung

- Kein komplettes Redesign aller HUD-Strings in diesem Dokument — Fokus Menü-Flow, Pre-Race, Shop, Ergebnis-Kurzform.
- Debug-Overlay bleibt aus dem Spieler-UI getrennt.

## Umsetzung in Godot (Anker)

- Globales Theme: `godot/ui/theme/main_theme.tres` (erweitern).
- Screen-Szenen: `godot/ui/screens/*.tscn`.
- Komponenten: `header_bar`, `track_preview_panel`, `odds_panel`, `relic_card` / `reward_card`.
