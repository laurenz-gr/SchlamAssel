# UI-Architektur (kanonischer Stack)

## Quelle der Wahrheit

| Bereich | Kanonisch | Legacy / Referenz |
|--------|-----------|-------------------|
| Spiel-UI im Vertical Slice | `godot/ui/gui_manager.tscn` + Screens unter `godot/ui/screens/*` | `godot/scenes/main/main.tscn` + `godot/scenes/ui/*` bleiben für parallele Flows, Tools und Snapshots, bis eine vollständige Migration beschlossen ist. |
| Theme & Komponenten | `godot/ui/theme/main_theme.tres`, `godot/ui/components/*` | Alte Panels in `scenes/ui` nutzen teils eigene Ninepatch-Szenen. |
| Audio-Events | `data/audio_manifest.json` → Dateien unter `godot/assets_audio/**` (siehe `AudioManager`) | — |

## Layout-Automatisierung

- `godot/scripts/dev/localization_layout_check.gd` prüft Label-/Button-Overflow für **Legacy-`scenes/ui/*`** und **`ui/screens/*`** (1280×720 pro Locale).
- Visuelle Regression: lokal `localization_visual_snapshots_runner.tscn` (siehe `docs/offene_punkte_und_plan.md`); optional CI-Job mit `xvfb-run`.

## Fokus & Input

- Shop: Kartenzeile ↔ `UiFooterActionBar` (primär/sekundär) über `focus_neighbor_*`.
- Pre-Race: `BetButton` ↔ Footer primär.
- `UiCardSelectable`: `ui_accept` und Fokus-Variationen am Theme.
