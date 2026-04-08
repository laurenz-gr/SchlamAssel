# Run Depth Ticket Plan (naechste 3 Sprints)

## Ziel
Aus der Content-Expansion einen direkt umsetzbaren Delivery-Backlog machen, mit:
- klaren Ticket-Grenzen,
- technischen Abhaengigkeiten,
- konkreten Godot-Dateien pro Task,
- verifizierbaren Akzeptanzkriterien.

## Teamannahme
- 1 Gameplay-Programmierer:in
- 1 UI/UX-Programmierer:in
- 1 Content/Tech-Design (Daten + Balancing)
- Audio/VFX als Shared-Stream (teilweise parallel)

## Sprint-Rahmen
- Sprint 1: Systemgrundlagen + Early-Impact
- Sprint 2: Build-Tiefe + Event-Varianz
- Sprint 3: Sonderrennen/Boss + Polish/Balancing

---

## Sprint 1 (Must-have Fundament)

### RD-001 Run-Map Basis + Knotenauswahl
- **Ziel:** Zwischen Rennen echte Pfadwahl mit Risiko-Labeln.
- **Betroffene Dateien:**
  - `godot/scripts/managers/run_state.gd`
  - `godot/scenes/main/main.gd`
  - `godot/scenes/ui/hud.gd`
  - `godot/scripts/managers/gui_manager.gd`
- **Umsetzung:**
  - Node-Datenstruktur (`type`, `risk`, `reward_hint`, `seed`).
  - Generierung von 2-3 Folgeknoten pro Rennabschluss.
  - Persistenz nur run-lokal in `RunState`.
- **Akzeptanzkriterien:**
  - Nach jedem Rennen erscheinen mindestens 2 Pfadoptionen.
  - Mindestens eine Option ist als `risky` markiert (wenn moeglich).
  - Auswahl beeinflusst naechsten Knotentyp nachweisbar.
- **Tests:**
  - Unit: Knoten-Generator liefert gueltige Knotenmatrix.
  - Manual: 3 Runs mit unterschiedlichen Pfaden spielbar.
- **Estimate:** 5 SP
- **Abhaengigkeiten:** keine

### RD-002 Meta-System `Aufseherdruck`
- **Ziel:** Soft-Eskalation statt reiner Difficulty-Kurve.
- **Betroffene Dateien:**
  - `godot/scripts/managers/run_state.gd`
  - `godot/scripts/managers/run_event_system.gd`
  - `godot/scenes/ui/hud.gd`
  - `godot/scenes/ui/result_panel.gd`
- **Umsetzung:**
  - Druckwert 0-100 + Schwellenstufen.
  - Triggerquellen (illegaler Mod, Risikoevent, aggressive Wette).
  - UI-Leiste + Result-Feedback.
- **Akzeptanzkriterien:**
  - Druck steigt/sinkt nachvollziehbar durch definierte Aktionen.
  - Ab Stufe 2 tauchen Kontrollevents haeufiger auf.
  - Spieler:innen sehen Ursache fuer Druckaenderung im Result.
- **Tests:**
  - Unit: Schwellenlogik und Clamp-Regeln.
  - Sim: 1.000 Headless-Runs ohne Overflow/Negativwerte.
- **Estimate:** 5 SP
- **Abhaengigkeiten:** RD-001

### RD-003 Neue Wettarten v1 (`top2`, `underdog_win`, `split_checkpoint`)
- **Ziel:** Fruehe Rennen weniger trivial durch alternative Risk-Profiles.
- **Betroffene Dateien:**
  - `godot/scenes/ui/betting_panel.gd`
  - `godot/scripts/managers/odds_calculator.gd`
  - `godot/scripts/managers/reward_generator.gd`
  - `tests/betting/odds.test.ts`
  - `tests/betting/settlement.test.ts`
- **Umsetzung:**
  - Neue BetType-Enum/IDs.
  - Odds- und Settlement-Logik pro Wettart.
  - Checkpoint-Auswertung an Race-Events anbinden.
- **Akzeptanzkriterien:**
  - Alle drei Wettarten abschliessbar und korrekt abgerechnet.
  - Odds reagieren auf Rennkontext (z. B. Außenseiterstatus).
  - Kein Einsatz ueber Budget moeglich.
- **Tests:**
  - Bestehende Betting-Tests erweitert + neue Cases je Wettart.
  - Manual: Wettschein zeigt korrekte Erklaertexte.
- **Estimate:** 8 SP
- **Abhaengigkeiten:** RD-001

### RD-004 Trackmods v1 (`wet_pockets`, `dust_lanes`, `lamp_hotspots`, `bait_checkpoints`)
- **Ziel:** Situative Rennbedingungen als Build-Treiber.
- **Betroffene Dateien:**
  - `godot/scripts/managers/race_simulator.gd`
  - `godot/scenes/race/race_scene.gd`
  - `godot/scenes/ui/pre_race_panel.gd`
  - `tests/sim/simulateRace.test.ts`
  - `tests/sim/events.test.ts`
- **Umsetzung:**
  - Trackmod-Hooks in Simulations-Ticks.
  - Regelzeile im Pre-Race-Panel.
  - Basis-VFX-/SFX-Hookcalls (falls Asset vorhanden).
- **Akzeptanzkriterien:**
  - Jeder Trackmod beeinflusst Rennen messbar.
  - Regeln werden vor Wettabgabe sichtbar erklaert.
  - Keine Sim-Abstuerze bei mehrfachen Mod-Kombinationen.
- **Tests:**
  - Sim-Verteilungstest je Trackmod.
  - Manual: visuell erkennbarer Effekt pro Mod.
- **Estimate:** 8 SP
- **Abhaengigkeiten:** RD-001

### RD-005 Lokalisierungs- und UI-Key-Paket v1
- **Ziel:** Neue Systeme sind voll lokalisiert und lesbar.
- **Betroffene Dateien:**
  - `godot/localization/de.po`
  - `godot/localization/en.po`
  - `docs/localization_dependency_plan.md`
  - `data/localization_needs_manifest.json`
- **Umsetzung:**
  - Einpflegen aller Must-have-UI-Keys.
  - Einpflegen von Wettarten-/Meta-/Trackmod-Keys.
- **Akzeptanzkriterien:**
  - Kein Missing-Key im Kernflow.
  - DE/EN konsistent in Wett-/HUD-/Result-Panels.
- **Tests:** Locale-Switch auf Titelbildschirm + kompletter Run.
- **Estimate:** 3 SP
- **Abhaengigkeiten:** RD-002, RD-003, RD-004

---

## Sprint 2 (Build-Tiefe + Event-Varianz)

### RD-006 Trait-/Relikt-Systemerweiterung v1
- **Ziel:** Build-Linien klar auseinanderlaufen lassen.
- **Scope:** 8 Traits + 6 Relikte (Must-have-Set aus Manifest).
- **Betroffene Dateien:**
  - `godot/scripts/managers/run_state.gd`
  - `godot/scripts/managers/race_simulator.gd`
  - `godot/scripts/managers/odds_calculator.gd`
  - `godot/scenes/ui/stable_panel.gd`
  - `godot/scenes/ui/shop_panel.gd`
  - `godot/scenes/ui/pre_race_panel.gd`
- **Umsetzung:**
  - Proc-Hooks fuer Klima, Trackmods, Checkpoints, Underdog.
  - Relikt-Effekte inkl. Stack/Status-UI.
  - Daten-Driven Bindung via `data/content_manifest.json`.
- **Akzeptanzkriterien:**
  - 3 klar unterscheidbare Build-Spielweisen in Playtests.
  - Keine einzelne Kombination > Zielkorridor (siehe Balancing-Risks).
  - UI zeigt aktive Proc-Gruende nachvollziehbar.
- **Tests:**
  - Sim-Regression fuer neue Procs.
  - Manual Build-Szenarien (Feuchte, Risiko, Checkpoint).
- **Estimate:** 13 SP
- **Abhaengigkeiten:** RD-003, RD-004

### RD-007 Event-Pool v2 (mind. 6 Events live)
- **Ziel:** Zwischenrennen-Entscheidungen mit echten Kosten/Nutzen.
- **Betroffene Dateien:**
  - `godot/scripts/managers/run_event_system.gd`
  - `godot/scenes/main/main.gd`
  - `godot/scenes/ui/result_panel.gd`
  - `godot/scripts/managers/telemetry_logger.gd`
  - `tests/sim/eventPicker.test.ts`
- **Umsetzung:**
  - Neue Events aus Manifest integrieren.
  - Gewichtssteuerung nach Druck/Klimaserie.
  - Event-Choice-UI und Result-Dokumentation.
- **Akzeptanzkriterien:**
  - Mindestens 6 neue Events treten in Testserie reproduzierbar auf.
  - Events koennen Runs in verschiedene Richtungen lenken.
  - Eventoptionen sind klar und lokalisiert.
- **Tests:**
  - Event-Picker-Tests auf Gewichtungen/Gates.
  - Telemetriepruefung (event pick distribution).
- **Estimate:** 8 SP
- **Abhaengigkeiten:** RD-002, RD-005

### RD-008 Feuchte/Trocken-Serie (`meta.moisture_cycle`)
- **Ziel:** Planbare Mini-Arcs statt reiner Zufallsfolge.
- **Betroffene Dateien:**
  - `godot/scripts/managers/run_state.gd`
  - `godot/scripts/managers/race_simulator.gd`
  - `godot/scenes/ui/hud.gd`
  - `godot/scenes/ui/pre_race_panel.gd`
- **Umsetzung:**
  - 3-Rennen-Klimazyklus + Restdauer.
  - Beeinflusst Trackmod-/Event-Gewichte.
  - HUD-Timeline + Tooltips.
- **Akzeptanzkriterien:**
  - Klima-Trend ist sichtbar und beeinflusst Spawnwahrscheinlichkeiten.
  - Spieler:innen koennen bewusst auf Trend reagieren.
- **Tests:**
  - RNG-Tests fuer Verteilungsgrenzen.
  - Manual: 2 Runs mit gegensetzlichen Klimatrends.
- **Estimate:** 5 SP
- **Abhaengigkeiten:** RD-004

### RD-009 Audio/VFX Bundle A Integration
- **Ziel:** Neue Entscheidungen haben sofortige sensorische Rueckmeldung.
- **Betroffene Dateien:**
  - `godot/scripts/managers/audio_manager.gd`
  - `godot/scripts/managers/vfx_manager.gd`
  - `godot/scenes/ui/betting_panel.gd`
  - `godot/scenes/race/race_scene.gd`
  - `data/audio_needs_manifest.json`
  - `data/vfx_needs_manifest.json`
- **Umsetzung:**
  - Must-have-Bundles aus `docs/audio_vfx_dependency_plan.md`.
  - Fallback-Mapping wenn Assets noch fehlen.
- **Akzeptanzkriterien:**
  - Keine hard-fails bei fehlendem Asset.
  - Neue Wettarten/Trackmods/Events haben eigenes Feedbackprofil.
- **Tests:** Smoke-Test aller Audio-/VFX-IDs im Manifest.
- **Estimate:** 5 SP
- **Abhaengigkeiten:** RD-003, RD-004, RD-007

---

## Sprint 3 (Sonderrennen, Boss, Polishing)

### RD-010 Sonderrennen v1 (`elite_risk_cup`, `blackout_sprint`)
- **Ziel:** Point-of-Excitement-Knoten mit starker, klarer Identitaet.
- **Betroffene Dateien:**
  - `godot/scenes/main/main.gd`
  - `godot/scripts/managers/race_simulator.gd`
  - `godot/scenes/ui/pre_race_panel.gd`
  - `godot/scenes/ui/hud.gd`
- **Umsetzung:**
  - Rule-Flag-Pipeline fuer Sonderrennen.
  - Intro-Banner + spezielle Regeltexte.
  - Reward-Anpassung pro Sonderrennen.
- **Akzeptanzkriterien:**
  - Sonderrennen sind klar unterscheidbar von Standardrennen.
  - Risiko/Reward fuehlt sich hoeher an, ohne unfair zu sein.
- **Tests:** Manual-Szenarien + telemetry compare zu Standardrennen.
- **Estimate:** 8 SP
- **Abhaengigkeiten:** RD-001, RD-004, RD-007

### RD-011 Bossrennen `terrarium_gauntlet` (3 Phasen)
- **Ziel:** Run-Finale mit wechselnden Bedingungen und Build-Check.
- **Betroffene Dateien:**
  - `godot/scenes/race/race_scene.gd`
  - `godot/scripts/managers/race_simulator.gd`
  - `godot/scenes/ui/hud.gd`
  - `godot/scenes/meta/game_over_screen.gd`
- **Umsetzung:**
  - Dreiphasige Rule-Swaps innerhalb eines Rennens.
  - Phasenanzeige + Rule-Change-Sting.
  - Klarer Endscreen-Hinweis auf Bossphase/Entscheidung.
- **Akzeptanzkriterien:**
  - Boss hat 3 klar erkennbare Phasen.
  - Runs werden nicht unnoetig laenger, aber dichter.
  - Erfolgs-/Misserfolgsgruende sind nachvollziehbar.
- **Tests:** 20 Boss-Simulationen + 5 manuelle Boss-Runs.
- **Estimate:** 13 SP
- **Abhaengigkeiten:** RD-010, RD-006, RD-009

### RD-012 Balancing + Telemetrie-Gates + Release-Kandidatur
- **Ziel:** Dominante Strategien vermeiden und Slice release-faehig machen.
- **Betroffene Dateien:**
  - `godot/scripts/managers/telemetry_logger.gd`
  - `godot/scripts/managers/odds_calculator.gd`
  - `godot/scripts/managers/reward_generator.gd`
  - `docs/balancing_risks.md`
  - `docs/playtest_checklist.md`
- **Umsetzung:**
  - KPI-Dash-Output (Pickrate, Bet-Nutzung, Druckspitzen, Boss-Clear).
  - Parametertuning laut Risikodokument.
  - RC-Checkliste mit pass/fail pro KPI.
- **Akzeptanzkriterien:**
  - Keine Build-/Wettart dominiert ausserhalb Zielkorridor.
  - Kein Progress-Blocker im Must-have-Kernflow.
  - KPI-Report pro Testbatch abrufbar.
- **Tests:** 100+ Sim-Runs + strukturierte Playtest-Session.
- **Estimate:** 8 SP
- **Abhaengigkeiten:** alle vorherigen Sprint-3-Tickets

---

## Kritischer Pfad
`RD-001 -> RD-003 -> RD-006 -> RD-010 -> RD-011 -> RD-012`

Wenn Zeit eng wird, zuerst fertigstellen:
1. `RD-001`, `RD-002`, `RD-003`, `RD-004`, `RD-005`
2. `RD-006`, `RD-007`
3. `RD-010`

`RD-011` kann als Feature-Flag nachgezogen werden, wenn RC-Termin drueckt.

## Fast-Track Minimalpaket (2-Wochen-Variante)
- In Scope: `RD-001`, `RD-002`, `RD-003`, `RD-004`, `RD-005`, reduziertes `RD-007` (nur 3 neue Events)
- Out of Scope: Bossphasen, aktive Relikte, Event-Ausloesewette
- Erwarteter Effekt: deutlich mehr Run-Agency bei kontrolliertem Produktionsaufwand

## Definition of Done fuer diese Ausbauphase
- Must-have-Tickets abgeschlossen.
- DE/EN-Lokalisierung fuer alle neuen Must-have-Inhalte vorhanden.
- Asset-Fehlen fuehrt nicht zu Laufzeitfehlern (Fallback aktiv).
- KPI-Batch zeigt keine klare Dominant Strategy.
- Mindestens 1 kompletter Run inkl. Sonderrennen ohne manuelle Dev-Eingriffe spielbar.
