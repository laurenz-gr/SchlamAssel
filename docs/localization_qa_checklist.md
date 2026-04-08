# Localization QA Checklist (`de`/`en`)

## Funktional
- [ ] Spiel startet mit gespeicherter Sprache (oder sinnvoller Systemsprache/Fallback `de`).
- [ ] Sprachwechsel im Titelmenü funktioniert (`Deutsch` / `English`).
- [ ] Sprachwahl bleibt nach Neustart erhalten.
- [ ] Keine sichtbaren Roh-Keys in der UI.

## UI-Abdeckung
- [ ] Titelbildschirm inkl. Tooltips lokalisiert.
- [ ] Pre-Race, Betting, Stable, Shop, Result, HUD, Endscreen lokalisiert.
- [ ] Track-/Trait-/Assel-/Upgrade-Texte lokalisiert.
- [ ] Renn-Event-Announcements lokalisiert.
- [ ] Post-Mortem lokalisiert.

## Dynamische Texte
- [ ] Budget (`HUD_BUDGET`) zeigt korrekte Werte.
- [ ] Rennen-Zähler (`HUD_RACE_INFO`) korrekt.
- [ ] Platz-Bet-Label nutzt dynamische Top-N-Anzeige.
- [ ] Resultat-/Auszahlungsblöcke formatieren alle Platzhalter korrekt.

## Layout / Lesbarkeit
- [ ] Keine abgeschnittenen Buttons/Titel in `de` und `en`.
- [ ] RichText-Blöcke (Pre-Race Details, Odds, Result) bleiben lesbar.
- [ ] Endscreen-Body wrappt korrekt.
- [ ] HUD-Announce bleibt bei längeren Texten lesbar.

## Encoding / Zeichen
- [ ] Umlaute/ß werden korrekt dargestellt (`ä ö ü Ä Ö Ü ß`).
- [ ] Keine Ersatzschreibweisen wie `fuer`, `ueber`, `ausser` in sichtbaren Texten.
- [ ] Übersetzungsdatei bleibt valides UTF-8.

## Regression
- [x] Run-Flow (Pre-Race -> Betting -> Race -> Result -> Stable -> Shop) unverändert funktionsfähig (headless UI-E2E, siehe unten).
- [ ] Race-Simulation, Wetten, Auswertung und Endscreen weiterhin korrekt.
- [ ] Keine Errors/Warnungen durch fehlende Translation-Keys.

## Letzter automatisierter Check (2026-04-06)

### Layout (Overflow, headless)
Ausgeführt mit:
- `godot4 --headless --path godot -s res://scripts/dev/localization_layout_check.gd`

Ergebnis:
- Locale `de`: 0 Overflow-Issues auf den geprüften Screens.
- Locale `en`: 0 Overflow-Issues auf den geprüften Screens.

Geprüfte Screens:
- `title_screen`, `hud`, `pre_race_panel`, `betting_panel`, `shop_panel`, `stable_panel`, `result_panel`, `game_over_screen`

### Run-Flow inkl. Main (Signals wie im Spiel, headless)
Ausgeführt mit:
- `./scripts/test-godot.sh` (enthält `run_ui_e2e.sh`)

Ergebnis:
- Vollständiger Durchlauf je Locale `de` und `en`: Pre-Race (Auswahl, Tooltip), Betting, Rennen bis Result, Stable, Shop, erneut Pre-Race (Rennindex 2) — **46 UI-Checks bestanden** (inkl. Smoke-Load von `main.tscn`).

### Visuelle PNG-Referenz (SubViewport, mit GPU)
Ausgeführt mit:
- `godot/scripts/dev/run_visual_snapshots.sh` (ruft **ohne** `--headless` auf, kurzes Fenster, dann `quit`)

Ergebnis (2026-04-06, lokal mit Display):
- Je Locale **8** Screens: Hauptmenü (`ui/screens/main_menu_screen`), Game-Over, HUD, Pre-Race, Betting, Stable, Shop, Result.
- Ausgabe: `godot/localization_snapshots/*.png` (per `.gitignore` nicht versioniert).

Stichprobe Betting (`de`/`en`): Texte vollständig lokalisiert, Umlaute ok, längere Zeilen (Quoten-Hinweis) lesbar; Layout wirkt konsistent zwischen Sprachen.

Hinweis: **CI ohne Display** kann dieselbe Szene nicht sinnvoll rasterisieren; dort weiterhin Harness + UI-E2E + Layout-Check nutzen, oder `xvfb-run` auf Linux.

### UI-Texturen
Unter `godot/assets/ui/` liegen die für `pre_race_panel` / `betting_panel` / `shop_panel` referenzierten Texturen (inkl. minimaler Platzhalter, wo nötig), sodass `main.tscn` im Headless-E2E zuverlässig instanziiert werden kann.

