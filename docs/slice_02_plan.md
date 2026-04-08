# Slice 02 Plan (Vertical Slice 2)

## Zielbild
Der zweite Slice erweitert den bestehenden Kernloop um:
- leichte Meta-Progression über mehrere Runs,
- ein modularisiertes Event-System (Pre/Mid/Post),
- bessere Erklärbarkeit im UI,
- eine belastbarere Balancing-Basis,
- robuste lokale Persistenz.

Scope bleibt absichtlich klein: keine Vollversion-Meta, kein Multiplayer, keine Account-/Cloud-Features.

## Annahmen
- Der bestehende 3-Rennen-Loop bleibt erhalten.
- `RunState` bleibt ausschließlich runtime-lokal.
- `GameState` trägt persistente Profil-/Meta-Daten.
- Alle neuen Texte sind über `tr(...)` lokalisiert.

## Phasenstatus

### Phase 1: Review bestehender Slice
- [x] Kernloop geprüft
- [x] Erweiterungspunkte dokumentiert
- [x] `docs/implementation_details.md` aktualisiert

### Phase 2: Persistenz-Grundlage
- [x] Profilspeicher in `user://profile.cfg`
- [x] fehlertolerantes Laden mit Defaults
- [x] Persistenz von Unlocks/Statistik/History
- [x] bestehende Locale-Persistenz beibehalten

### Phase 3: Meta-Progression light
- [x] Unlock-Logik (Tracks, Relikte, Event-Typen)
- [x] Run-History mit letzten Runs
- [x] Meta-Übersicht im Titel-/Endscreen

### Phase 4: Event-System
- [x] neues Modul `run_event_system.gd`
- [x] Pre-Race Events inkl. Effekte
- [x] Mid-Race Event-Auswahl modularisiert
- [x] Post-Race Events inkl. Reward-/Budget-Folgen

### Phase 5: Erklärbarkeit & UX
- [x] zusätzliche Tooltips (Details/Track)
- [x] Quoten-Erklärzeile in Wett-UI
- [x] Result-Abschnitte für Event-Folgen
- [x] Why-you-won/Why-you-lost Hinweise

### Phase 6: Balancing-Basis
- [x] Quotenmodell mit leichter Overround-Logik
- [x] Varianz stärker track-/hazard-gekoppelt
- [x] Reward-Risiko über Event-Boni/-Kosten feinjustiert

### Phase 7: Integration & QA
- [x] Headless-Harness grün
- [x] 3-Rennen-E2E weiter intakt
- [x] Persistenzpfad integriert
- [x] Dokumentationssatz erweitert

## Implementierte Dateien (Kern)
- `godot/scripts/managers/game_state.gd`
- `godot/scripts/managers/run_state.gd`
- `godot/scripts/managers/run_event_system.gd`
- `godot/scripts/managers/race_simulator.gd`
- `godot/scripts/managers/odds_calculator.gd`
- `godot/scripts/managers/reward_generator.gd`
- `godot/scenes/main/main.gd`
- `godot/scenes/meta/title_screen.gd`
- `godot/scenes/meta/game_over_screen.gd`
- `godot/scenes/ui/pre_race_panel.gd`
- `godot/scenes/ui/betting_panel.gd`
- `godot/localization/de.po`
- `godot/localization/en.po`

## QA-Minimum für diesen Slice
- 1 kompletter Run (3 Rennen) manuell spielbar.
- Danach Neustart bis Titel: Meta-Zeilen und History sichtbar.
- Nach weiterem Run: neue Unlocks werden im Endscreen ausgewiesen.
- Wett-UI zeigt Quotenfaktoren.
- Ergebnis-UI zeigt Event-Folgen + Why-Block.
