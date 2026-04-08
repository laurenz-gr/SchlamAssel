# Vertical Slice Implementation Details

## Status
Stand: erster vollständig spielbarer Vertical Slice ist im Kern umgesetzt und dokumentiert.

## Phase 1 - Grundgerüst
- **Umgesetzt in:**
  - `godot/scenes/meta/title_screen.tscn`
  - `godot/scenes/meta/title_screen.gd`
  - `godot/scenes/main/main.tscn`
  - `godot/scenes/main/main.gd`
  - `godot/scripts/managers/run_state.gd`
  - `godot/scripts/managers/gui_manager.gd`
- **Ergebnis:** Startscreen, Run-Start, zentrale Phasensteuerung, saubere Panel-Navigation.

## Phase 2 - Datenmodell
- **Umgesetzt in:**
  - `godot/scripts/data/assel_data.gd`
  - `godot/scripts/data/trait_data.gd`
  - `godot/scripts/data/track_data.gd`
  - `godot/scripts/data/upgrade_data.gd`
  - `godot/data/assels/*.tres`
  - `godot/data/traits/*.tres`
  - `godot/data/tracks/*.tres`
  - `godot/data/upgrades/*.tres`
- **Ergebnis:** 6 Asseln, mehrere Traits/Tracks/Upgrades, Nutzung im UI und in der Simulation.

## Phase 3 - Pre-Race + Betting UI
- **Umgesetzt in:**
  - `godot/scenes/ui/pre_race_panel.tscn`
  - `godot/scenes/ui/pre_race_panel.gd`
  - `godot/scenes/ui/betting_panel.tscn`
  - `godot/scenes/ui/betting_panel.gd`
  - `godot/scenes/ui/hud.gd`
- **Ergebnis:** Asselvergleich, Track-Infos, Budget/Quoten, Wettbestätigung, Invalid-Input-Handling.

## Phase 4 - Rennsimulation
- **Umgesetzt in:**
  - `godot/scenes/race/race_scene.tscn`
  - `godot/scenes/race/race_scene.gd`
  - `godot/scripts/managers/race_simulator.gd`
- **Ergebnis:** kurzes sichtbares Rennen mit Platzierung, Event-Modifikatoren, Audio/VFX-Hooks.

## Phase 5 - Result Screen + Rewards
- **Umgesetzt in:**
  - `godot/scenes/ui/result_panel.tscn`
  - `godot/scenes/ui/result_panel.gd`
  - `godot/scenes/ui/stable_panel.tscn`
  - `godot/scenes/ui/stable_panel.gd`
  - `godot/scenes/ui/shop_panel.tscn`
  - `godot/scenes/ui/shop_panel.gd`
  - `godot/scripts/managers/reward_generator.gd`
  - `godot/scripts/managers/post_mortem.gd`
- **Ergebnis:** Resultat inkl. Auszahlung/Erklärung, Upgrade-Auswahl, Übergang zum nächsten Rennen.

## Phase 6 - 3-Rennen-Run
- **Umgesetzt in:**
  - `godot/scripts/managers/run_state.gd`
  - `godot/scenes/main/main.gd`
  - `godot/scenes/meta/game_over_screen.tscn`
  - `godot/scenes/meta/game_over_screen.gd`
- **Ergebnis:** vollständiger 3-Rennen-Lauf mit Boss-Strecke im dritten Rennen und Restart-Flow.

## Phase 7 - Polish + Stabilität
- **Umgesetzt in:**
  - `godot/scripts/managers/gui_manager.gd` (kleine Fade-Transitions)
  - Tooltips in `title_screen.gd`, `pre_race_panel.gd`, `betting_panel.gd`, `stable_panel.gd`, `result_panel.gd`, `shop_panel.gd`
  - Harness: `godot/scripts/dev/test_harness.gd`
- **Ergebnis:** weniger Flow-Brüche, bessere Lesbarkeit, reproduzierbare Basisprüfung.

## Risiken
- **Balancing-Drift:** Quoten und Eventstärke können mit neuen Inhalten schnell kippen.
- **UI-Textdichte:** Resultat- und Wetttexte sind aktuell bewusst informationsreich, aber kompakt.
- **Asset-Abhängigkeiten:** einige UI- und Icon-Pfade basieren auf vorhandenen Platzhalter-/Produktionstexturen.

## Offene Punkte
- Feinere Audio-Mischung (Lautheitsabgleich zwischen UI/Race/Stings).
- Optionaler Speed-Up-Button im Rennen für schnellere Replays.
- Erweiterte Ingame-Tooltips (Trait-Details beim Hover mit konkreten Zahlen).

## Slice 02 - Phase 1 Review (Stand jetzt)

### Kernloop-Check
- Der bestehende 3-Rennen-Loop bleibt intakt (`PRE_RACE -> BETTING -> RACING -> RESULT -> STABLE -> SHOP`).
- Der zentrale Orchestrator bleibt `godot/scenes/main/main.gd`; keine Ablösung der vorhandenen Phasenstruktur.
- Run-lokaler Zustand bleibt in `RunState`, persistente Daten in `GameState`.

### Technische Schulden (gezielt dokumentiert)
- `main.gd` ist weiterhin ein starker Integrationsknoten (viele Zuständigkeiten in einer Datei).
- Lokalisierungsdateien (`de.po`, `en.po`) wachsen schnell; mittelfristig ist eine Segmentierung sinnvoll.
- Es gibt weiterhin keinen separaten "Meta/Progression Screen" als eigene Szene, nur integrierte Anzeigen.
- Balancing ist regelbasiert und bewusst leichtgewichtig; keine externe Kurven-/Data-Driven-Pipeline.

### Erweiterungspunkte
- **Meta-Persistenz:** `godot/scripts/managers/game_state.gd` (Profil, Unlocks, Run-History).
- **Event-System modular:** `godot/scripts/managers/run_event_system.gd` (Pre/Mid/Post Auswahl + Effekte).
- **Racing-Hooks:** `godot/scripts/managers/race_simulator.gd` (Mid-Events, Event-Chance).
- **Erklärbarkeit:** `godot/scripts/managers/odds_calculator.gd` + Result-Abschnitte in `main.gd`.
- **Meta-UI:** `godot/scenes/meta/title_screen.gd` und `godot/scenes/meta/game_over_screen.gd`.

### Slice-02 Ergebniszusammenfassung
- Persistente Meta-Daten (Unlocks/Stats/History) lokal und fehlertolerant umgesetzt.
- Pre/Mid/Post-Events mit lesbaren Auswirkungen eingebaut.
- Why-you-won/why-you-lost + Quoten-Erklärung ergänzt.
- Quoten-/Varianz-Logik leicht nachgeschärft.
- Harness weiterhin grün (`godot4 --headless --path "./godot" -s res://scripts/dev/test_harness.gd`).
