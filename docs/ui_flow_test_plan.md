# UI-Flow-Testplan

## Ziel

Sicherstellen, dass der Kernfluss ohne Sackgassen funktioniert und zentrale UI-Aktionen die richtigen Signale/Zustandswechsel ausloesen.

## Scope (automatisiert)

- Screen-Wechsel in Hauptfluss:
  - Title/Main -> PreRace -> Race -> Result -> Shop -> PreRace
- Kritische Buttons:
  - Start/Weiter/Zurueck/Bet bestaetigen/Shop auswaehlen
- Tooltip- und Modal-Grundverhalten

## Nicht-Ziel (manuell testen)

- Pixelgenaue Layout-Details
- subjektive Text-/Spacing-Anmutung
- VFX-/Animation-Qualitaet

## Testansatz

- Integrationstests instanziieren Screens und triggern Signale.
- Smoke-Tests pruefen nur "ladbar + grundlegender Wechsel moeglich".
- Keine fragilen Assertions auf exakte Koordinaten oder Frame-Timings.

## Kernfaelle

- UIF-001: Buttons feuern erwartete Signale.
- UIF-002: Router erreicht jeden Pflichtscreen.
- UIF-003: Tooltip zeigt/versteckt robust.
- UIF-004: Modale Dialoge blockieren und geben Fokus korrekt zurueck.

## Failure-Hinweise

- Fehlendes Signal -> direkte Regression im Flow.
- Sackgasse im Routing -> P0-Blocker.
- UI-Ladungsfehler -> Smoke-Fail, Merge blocken.
