# Jira Backlog: Run Depth Expansion

## Projekt-Setup (Vorschlag)

- **Projekt-Key:** `SA`
- **Issue-Typen:** Epic, Story, Task, Sub-task
- **Story Point Scale:** Fibonacci (1, 2, 3, 5, 8, 13)
- **Komponenten:** `Gameplay`, `UI`, `Content`, `Audio`, `VFX`, `Localization`, `QA`

## Epics

### Epic 1

- **Summary:** `Run-Struktur und Risiko-Eskalation`
- **Issue Type:** Epic
- **Epic Name:** `Run Structure & Escalation`
- **Labels:** `run-depth`, `must-have`, `systems`
- **Beschreibung (kurz):** Verzweigte Run-Knoten und Aufseherdruck als neue Entscheidungsachse.

### Epic 2

- **Summary:** `Build-Tiefe und Event-Varianz`
- **Issue Type:** Epic
- **Epic Name:** `Build Depth & Event Variety`
- **Labels:** `run-depth`, `must-have`, `content`
- **Beschreibung (kurz):** Neue Traits/Relikte/Events plus Feuchte-Trocken-Serie fuer unterschiedliche Build-Linien.

### Epic 3

- **Summary:** `Sonderrennen, Boss und Release-Balancing`
- **Issue Type:** Epic
- **Epic Name:** `Special Races & Boss`
- **Labels:** `run-depth`, `slice-2`, `polish`
- **Beschreibung (kurz):** Sonderrennen/Boss, finaler Balancing-Loop, Telemetrie-Gates.

---

## Stories (Jira-Copy/Paste)

## SA-RD-001

- **Issue Type:** Story
- **Epic Link:** `Run Structure & Escalation`
- **Summary:** `Run-Map Basis mit Knotenauswahl implementieren`
- **Labels:** `run-depth`, `must-have`, `gameplay`, `ui`
- **Components:** `Gameplay`, `UI`
- **Story Points:** `5`
- **Depends On:** `-`
- **Description:**
  - Neue run-lokale Knotenstruktur mit Typ, Risiko und Seed einfuehren.
  - Nach jedem Rennen 2-3 Folgeknoten generieren.
  - UI fuer Knotenauswahl inkl. Risiko-Label anzeigen.
- **Affected Files:**
  - `godot/scripts/managers/run_state.gd`
  - `godot/scenes/main/main.gd`
  - `godot/scenes/ui/hud.gd`
  - `godot/scripts/managers/gui_manager.gd`
- **Acceptance Criteria:**
  - Nach jedem Rennen sind mindestens 2 Pfadoptionen sichtbar.
  - Wenn technisch moeglich existiert mindestens 1 `risky`-Option.
  - Knotenauswahl beeinflusst den naechsten Rennkontext.
- **Test Notes:**
  - Manual: 3 Runs mit unterschiedlichen Pfadwahlen.
  - Unit: Knoten-Generator liefert gueltige und reproduzierbare Seeds.

## SA-RD-002

- **Issue Type:** Story
- **Epic Link:** `Run Structure & Escalation`
- **Summary:** `Meta-System Aufseherdruck integrieren`
- **Labels:** `run-depth`, `must-have`, `gameplay`, `telemetry`
- **Components:** `Gameplay`, `UI`, `QA`
- **Story Points:** `5`
- **Depends On:** `SA-RD-001`
- **Description:**
  - Druckwert (0-100) und Schwellenstufen einfuehren.
  - Triggerquellen und Senkungsquellen verbinden.
  - HUD-Leiste und Result-Feedback fuer Druckaenderungen anzeigen.
- **Affected Files:**
  - `godot/scripts/managers/run_state.gd`
  - `godot/scripts/managers/run_event_system.gd`
  - `godot/scenes/ui/hud.gd`
  - `godot/scenes/ui/result_panel.gd`
- **Acceptance Criteria:**
  - Druckwerte bleiben innerhalb gueltiger Grenzen.
  - Hoehere Druckstufen erhoehen Kontrollevent-Wahrscheinlichkeit.
  - Spieler erhalten klare Ursache fuer Druckaenderungen.
- **Test Notes:**
  - Sim: 1.000 Runs ohne Overflow.
  - Manual: Druckanstieg und -abbau nachvollziehbar.

## SA-RD-003

- **Issue Type:** Story
- **Epic Link:** `Run Structure & Escalation`
- **Summary:** `Neue Wettarten v1 implementieren (Top2, Underdog, Checkpoint)`
- **Labels:** `run-depth`, `must-have`, `betting`
- **Components:** `Gameplay`, `UI`, `QA`
- **Story Points:** `8`
- **Depends On:** `SA-RD-001`
- **Description:**
  - Neue Wettarten und Settlement-Logik einfuehren.
  - Odds-Kalkulation pro Wettart erweitern.
  - Wettschein und Tooltips aktualisieren.
- **Affected Files:**
  - `godot/scenes/ui/betting_panel.gd`
  - `godot/scripts/managers/odds_calculator.gd`
  - `godot/scripts/managers/reward_generator.gd`
  - `tests/betting/odds.test.ts`
  - `tests/betting/settlement.test.ts`
- **Acceptance Criteria:**
  - Alle 3 Wettarten koennen gesetzt und korrekt abgerechnet werden.
  - Odds variieren plausibel nach Rennkontext.
  - Budgetgrenzen und Fehlerpfade bleiben stabil.
- **Test Notes:**
  - Unit-Tests fuer Odds + Settlement je Wettart.
  - Manual fuer Wettschein-UX.

## SA-RD-004

- **Issue Type:** Story
- **Epic Link:** `Run Structure & Escalation`
- **Summary:** `Trackmods v1 in Simulation und UI integrieren`
- **Labels:** `run-depth`, `must-have`, `simulation`
- **Components:** `Gameplay`, `UI`, `VFX`, `Audio`
- **Story Points:** `8`
- **Depends On:** `SA-RD-001`
- **Description:**
  - `wet_pockets`, `dust_lanes`, `lamp_hotspots`, `bait_checkpoints` aktivieren.
  - Pre-Race-Regelzeile und Visual-Hooks ergaenzen.
- **Affected Files:**
  - `godot/scripts/managers/race_simulator.gd`
  - `godot/scenes/race/race_scene.gd`
  - `godot/scenes/ui/pre_race_panel.gd`
  - `tests/sim/simulateRace.test.ts`
  - `tests/sim/events.test.ts`
- **Acceptance Criteria:**
  - Jeder Trackmod beeinflusst Sim-Werte messbar.
  - Trackmod-Regeln sind vor Wettabgabe lesbar.
  - Mehrfach-Trackmods verursachen keine Laufzeitfehler.
- **Test Notes:**
  - Sim-Verteilungschecks pro Trackmod.
  - Manual mit sichtbarem Effekt pro Mod.

## SA-RD-005

- **Issue Type:** Story
- **Epic Link:** `Run Structure & Escalation`
- **Summary:** `Lokalisierungs- und UI-Key-Paket fuer Must-have liefern`
- **Labels:** `run-depth`, `must-have`, `localization`
- **Components:** `Localization`, `UI`
- **Story Points:** `3`
- **Depends On:** `SA-RD-002, SA-RD-003, SA-RD-004`
- **Description:**
  - Neue UI-Keys und Content-Keys in DE/EN einpflegen.
  - Fehlende Keys in den neuen Panels beheben.
- **Affected Files:**
  - `godot/localization/de.po`
  - `godot/localization/en.po`
  - `data/localization_needs_manifest.json`
- **Acceptance Criteria:**
  - Kein Missing-Key im Must-have-Kernflow.
  - Sprache DE/EN ueber alle neuen Systeme konsistent.
- **Test Notes:**
  - Locale-Switch + kompletter Run in beiden Sprachen.

## SA-RD-006

- **Issue Type:** Story
- **Epic Link:** `Build Depth & Event Variety`
- **Summary:** `Trait-/Relikt-Erweiterung v1 umsetzen`
- **Labels:** `run-depth`, `must-have`, `content`, `builds`
- **Components:** `Gameplay`, `Content`, `UI`
- **Story Points:** `13`
- **Depends On:** `SA-RD-003, SA-RD-004`
- **Description:**
  - 8 Traits + 6 Relikte aus Must-have-Manifest integrieren.
  - Procs fuer Klima, Checkpoint, Underdog und Chaos anbinden.
  - Tooltips und Statusanzeigen erweitern.
- **Affected Files:**
  - `godot/scripts/managers/run_state.gd`
  - `godot/scripts/managers/race_simulator.gd`
  - `godot/scripts/managers/odds_calculator.gd`
  - `godot/scenes/ui/stable_panel.gd`
  - `godot/scenes/ui/shop_panel.gd`
  - `godot/scenes/ui/pre_race_panel.gd`
- **Acceptance Criteria:**
  - Mindestens 3 klar unterschiedliche Build-Linien spielbar.
  - Procs sind im UI nachvollziehbar.
  - Kein eindeutiger Dominatorbuild in erstem Testbatch.
- **Test Notes:**
  - Sim-Regressionen + kuratierte Build-Playtests.

## SA-RD-007

- **Issue Type:** Story
- **Epic Link:** `Build Depth & Event Variety`
- **Summary:** `Event-Pool v2 mit 6+ neuen Events live bringen`
- **Labels:** `run-depth`, `must-have`, `events`
- **Components:** `Gameplay`, `Content`, `UI`, `QA`
- **Story Points:** `8`
- **Depends On:** `SA-RD-002, SA-RD-005`
- **Description:**
  - Neue Eventdefinitions inkl. Gewichtung und Gates integrieren.
  - Event-Choice-UI und Result-Dokumentation erweitern.
- **Affected Files:**
  - `godot/scripts/managers/run_event_system.gd`
  - `godot/scenes/main/main.gd`
  - `godot/scenes/ui/result_panel.gd`
  - `godot/scripts/managers/telemetry_logger.gd`
  - `tests/sim/eventPicker.test.ts`
- **Acceptance Criteria:**
  - Mindestens 6 neue Events treten reproduzierbar auf.
  - Eventfolgen sind spielrelevant und sichtbar.
  - Evententscheidungen sind lokalisiert und eindeutig.
- **Test Notes:**
  - Event-Verteilungsanalyse + manuelle Choice-Checks.

## SA-RD-008

- **Issue Type:** Story
- **Epic Link:** `Build Depth & Event Variety`
- **Summary:** `Feuchte/Trocken-Serie als Run-Meta einbauen`
- **Labels:** `run-depth`, `must-have`, `meta`
- **Components:** `Gameplay`, `UI`
- **Story Points:** `5`
- **Depends On:** `SA-RD-004`
- **Description:**
  - 3-Rennen-Klimazyklus und Restdauer verwalten.
  - Einfluss auf Trackmod-/Event-Gewichte herstellen.
  - HUD-Timeline fuer Trend anzeigen.
- **Affected Files:**
  - `godot/scripts/managers/run_state.gd`
  - `godot/scripts/managers/race_simulator.gd`
  - `godot/scenes/ui/hud.gd`
  - `godot/scenes/ui/pre_race_panel.gd`
- **Acceptance Criteria:**
  - Trend wird korrekt angezeigt und aktualisiert.
  - Trend beeinflusst Spawnwahrscheinlichkeiten nachweisbar.
- **Test Notes:**
  - Verteilungs-Tests ueber mehrere Seeds.

## SA-RD-009

- **Issue Type:** Story
- **Epic Link:** `Build Depth & Event Variety`
- **Summary:** `Audio/VFX Bundle A technisch integrieren`
- **Labels:** `run-depth`, `must-have`, `audio`, `vfx`
- **Components:** `Audio`, `VFX`, `Gameplay`, `UI`
- **Story Points:** `5`
- **Depends On:** `SA-RD-003, SA-RD-004, SA-RD-007`
- **Description:**
  - Must-have-Audio/VFX-IDs registrieren und triggern.
  - Fallback-Mapping fuer fehlende Assets sicherstellen.
- **Affected Files:**
  - `godot/scripts/managers/audio_manager.gd`
  - `godot/scripts/managers/vfx_manager.gd`
  - `godot/scenes/ui/betting_panel.gd`
  - `godot/scenes/race/race_scene.gd`
  - `data/audio_needs_manifest.json`
  - `data/vfx_needs_manifest.json`
- **Acceptance Criteria:**
  - Keine hard-fails bei fehlenden Assets.
  - Neue Systeme haben eindeutig differenziertes Feedback.
- **Test Notes:**
  - Smoke-Test aller neuen Audio/VFX-IDs.

## SA-RD-010

- **Issue Type:** Story
- **Epic Link:** `Special Races & Boss`
- **Summary:** `Sonderrennen v1 (Elite Risk Cup + Blackout Sprint)`
- **Labels:** `run-depth`, `must-have`, `special-race`
- **Components:** `Gameplay`, `UI`, `Content`
- **Story Points:** `8`
- **Depends On:** `SA-RD-001, SA-RD-004, SA-RD-007`
- **Description:**
  - Zwei Sonderrennen als optionale Hochrisiko-Knoten.
  - Rule-Flag-Pipeline + Intro-Banner + Reward-Anpassung.
- **Affected Files:**
  - `godot/scenes/main/main.gd`
  - `godot/scripts/managers/race_simulator.gd`
  - `godot/scenes/ui/pre_race_panel.gd`
  - `godot/scenes/ui/hud.gd`
- **Acceptance Criteria:**
  - Sonderrennen unterscheiden sich klar von Standardrennen.
  - Risiko/Reward ist nachvollziehbar hoeher.
- **Test Notes:**
  - Vergleichstelemetrie Standard vs Sonderrennen.

## SA-RD-011

- **Issue Type:** Story
- **Epic Link:** `Special Races & Boss`
- **Summary:** `Bossrennen Terrarium-Gauntlet mit 3 Phasen`
- **Labels:** `run-depth`, `must-have`, `boss`
- **Components:** `Gameplay`, `UI`, `Audio`, `VFX`
- **Story Points:** `13`
- **Depends On:** `SA-RD-010, SA-RD-006, SA-RD-009`
- **Description:**
  - Bossrennen mit drei Rule-Swap-Phasen.
  - Phasenanzeige und akustisch-visuelle Wechsel.
  - Endscreen-Erklaerung fuer Boss-Verlauf.
- **Affected Files:**
  - `godot/scenes/race/race_scene.gd`
  - `godot/scripts/managers/race_simulator.gd`
  - `godot/scenes/ui/hud.gd`
  - `godot/scenes/meta/game_over_screen.gd`
- **Acceptance Criteria:**
  - Drei klar erkennbare Bossphasen vorhanden.
  - Rule-Swaps sind telegraphed und fair.
  - Run bleibt dicht, nicht bloated.
- **Test Notes:**
  - 20 Boss-Simulationen + 5 manuelle Boss-Runs.

## SA-RD-012

- **Issue Type:** Story
- **Epic Link:** `Special Races & Boss`
- **Summary:** `Balancing-Gates und Release-Kandidatur`
- **Labels:** `run-depth`, `must-have`, `balancing`, `release`
- **Components:** `Gameplay`, `QA`, `Content`
- **Story Points:** `8`
- **Depends On:** `SA-RD-011`
- **Description:**
  - KPI-Tracking fuer Build-/Wettdominanz ausbauen.
  - Parameter-Tuning nach `docs/balancing_risks.md`.
  - RC-Checkliste mit pass/fail anhand Zielkorridoren.
- **Affected Files:**
  - `godot/scripts/managers/telemetry_logger.gd`
  - `godot/scripts/managers/odds_calculator.gd`
  - `godot/scripts/managers/reward_generator.gd`
  - `docs/balancing_risks.md`
  - `docs/playtest_checklist.md`
- **Acceptance Criteria:**
  - Keine klare Dominant Strategy ausserhalb Zielkorridor.
  - Must-have-Flow komplett stabil.
  - KPI-Report pro Testbatch vorhanden.
- **Test Notes:**
  - 100+ Sim-Runs + strukturierte Playtest-Session.

---

## Quick Import Mapping (CSV-Spalten)

Wenn ihr per CSV in Jira importiert, nutzt mindestens:

- `Issue Type`
- `Summary`
- `Description`
- `Epic Name` (nur fuer Epics)
- `Epic Link` (nur fuer Stories)
- `Labels`
- `Components`
- `Story Points`

## Definition of Done (global, fuer alle Stories)

- Feature im Ziel-Flow spielbar ohne Dev-Eingriff.
- DE/EN Lokalisierung fuer neue UI/Content-Texte vorhanden.
- Keine Runtime-Fehler bei fehlenden Audio/VFX-Assets (Fallback aktiv).
- Relevante Unit-/Sim-/Manual-Tests aktualisiert und dokumentiert.