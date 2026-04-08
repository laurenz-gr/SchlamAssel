# Testpyramide fuer dieses Projekt

## Zielbild

Schwerpunkt liegt unten in der Pyramide: viele schnelle, stabile Logiktests; oben nur wenige langsame End-to-End-nahe Tests.

## Verteilung (Richtwert)

- **Unit: 60-70%**
  - OddsCalculator, RewardGenerator, RunState, GameState-Profile/Unlocks, Validatoren.
- **Integration: 20-30%**
  - RaceSimulator + RunState + Track/Traits.
  - Run-Flow (PreRace -> Race -> Result -> Shop -> naechstes Rennen).
  - Save/Load-Roundtrip inklusive Upgrade/Unlock-Fortschritt.
- **Smoke: 5-10%**
  - Main/UI-Szenen laden.
  - Kernfluss startet ohne harte Fehler.
  - Localization-UTF8/Layout-Guards.
- **Manuell: verpflichtend**
  - Fun, Balance, UX-Lesbarkeit, Audio/VFX-Wirkung.

## Unit-Tests: Fokus

- deterministisch, keine Timingschleifen
- keine echten Dateisystem-Nebenwirkungen
- Verhalten ueber oeffentliche API

## Integrationstests: Fokus

- Systemuebergaenge
- Seed-Determinismus ueber mehrere Komponenten
- echte Resources/Fixtures statt vollgemockter Welten

## Smoke-Tests: Fokus

- schnell (Ziel: wenige Minuten Gesamtzeit)
- binar: startet/laedt/feuert Basissignale oder nicht
- keine tiefen Balance-Assertions

## Manuelle Tests: Fokus

- qualitative Fragen, die keine robuste, objektive Assert-Basis haben
- bewusst dokumentiert in Checklisten

## Was wir explizit nicht tun

- Keine 100%-Coverage als Ziel.
- Keine pixelgenauen Snapshot-Tests fuer UI-Layout.
- Keine "alles End-to-End" Strategie fuer jede Regel.
