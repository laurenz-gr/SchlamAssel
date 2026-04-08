# Regression-Risiken und Abwehr

## Hoechste Risiken (P0)

1. **Wettoekonomie driftet still**
   - Risiko: falsche Auszahlungen, negatives Budget, unfaire Quoten.
   - Abwehr: OD-001..006, feste Seed-Faelle, Snapshot erwarteter Budgetdeltas.

2. **Run-State-Uebergaenge brechen**
   - Risiko: Softlocks oder falsches Run-Ende.
   - Abwehr: RF-001..004 plus Smoke-Flow.

3. **Save/Load korruptiert Progress**
   - Risiko: verlorene Unlocks, kaputte Profile.
   - Abwehr: SL-001..005 mit kaputten/alten/teilweisen Daten.

4. **Content-Drift (Dateninkonsistenzen)**
   - Risiko: Runtime-Crashs erst spaet im Lauf.
   - Abwehr: DV-001..007 auf jede Content-Aenderung.

5. **Lokalisierung fehlerhaft**
   - Risiko: fehlende Keys, defekte Platzhalter, Umlaute kaputt.
   - Abwehr: L10N-001..003 plus UTF8-Guard.

## Hohe Risiken (P1)

- Race-Sim-Balance kippt unbemerkt durch Trait/Track/Event-Interaktionen.
- Reward-/Upgrade-Effekte stacken falsch.
- UI-Screenwechsel werden durch Refactors fragil.

## Mittlere Risiken (P2)

- Tooltip-/Modal-Sonderfaelle.
- Uebersetzte Strings erzeugen seltene Overflow-Faelle.

## Regression-Policy

- Jeder produktive Bug bekommt eine **regression test ID**.
- Kein Bugfix ohne reproduzierenden Test.
- Regression-Suite bleibt klein, schnell, repraesentativ.
- Veraltete Regressionstests nur entfernen, wenn Risiko dauerhaft entfallen ist (dokumentieren).

## Trigger fuer Pflicht-Regressionstests

- Aenderung an `odds_calculator.gd`, `race_simulator.gd`, `run_state.gd`, `game_state.gd`
- Aenderung an Datenformaten oder Unlock-Regeln
- Aenderung an Lokalisierungs-Key-Mapping
- UI-Router/Signalmap-Refactors
