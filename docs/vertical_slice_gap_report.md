# Vertical Slice Gap Report

## Executive Summary (größte Lücken)
1. **Pause/Produktsteuerung fehlt komplett** im aktiven Flow (`ui/`), dadurch kein sauberer Mid-Run-Abbruch, kein Return-to-Menu-Schutz, kein In-Run-Settings-Zugriff.
2. **Victory/Game-Over fehlen im aktiven Flow**; Endlogik landet aktuell in Meta statt klarer Enddramaturgie.
3. **Run-Entscheidungstiefe ist im aktiven Flow zu dünn** (Betting stark vereinfacht, wenige echte Trade-offs).
4. **Main-Menu-Hülle unvollständig** (`Fortsetzen`, `Credits/Info`, `Version`, `Beenden` fehlen).
5. **Architektur ist geteilt in zwei Flows** (`ui/` vs `scenes/main`), was Integration, QA und Balancing verzögert.

## Top-10 To-Dos (priorisiert)
1. Pause-Menü mit sauberem Pause-State und Confirm-Dialogs implementieren.
2. Victory- und Game-Over-Screen in aktivem `ui/`-Stack ergänzen.
3. End-to-End-Flow fixieren: `Main Menu -> Run -> Pause -> Result -> Endscreen -> Main Menu`.
4. Settings vollständig machen: Audio-Busse + UI-Scale wirklich anwenden und speichern.
5. Main-Menu vervollständigen: `Fortsetzen` (nur falls valid), `Credits/Info`, `Version`, `Beenden`.
6. Einheitlichen Modal-/Menu-Stack im `ui/`-Stack einführen.
7. Confirm/Cancel-Standards für riskante Aktionen etablieren.
8. Why-you-won/Why-you-lost im aktiven Result-Screen auf Legacy-Niveau heben.
9. UI-Sackgassen schließen (Sekundäraktionen korrekt verdrahten).
10. Produktfluss-Smoke-Tests für aktiven Stack ergänzen.

## Kleinster starker nächster Playtest-Meilenstein
- Ziel: in 1 Sprint ein **kohärenter “Alpha Vertical Slice”**.
- Minimalumfang:
  - Pause-Menü + Confirm-Flow.
  - Victory/GameOver-Endknoten im aktiven Flow.
  - Main-Menu um `Credits/Info/Version/Beenden` ergänzen.
  - Settings: Audio + Scale wirksam/persistiert.
  - 1 automatisierter Flow-Test: `Title -> New Run -> Pause -> Resume -> Result -> Endscreen -> Main Menu`.

## Vollständiger Near-Final-Slice-Plan

### Phase A — Flow-Konsolidierung (Muss vor Playtest)
- Einen kanonischen UI-Flow festlegen (`ui/` als Hauptpfad).
- Endzustände, Pause, Confirm-Dialoge integrieren.
- Rückkehrpfade aus jedem Screen eindeutig machen.

### Phase B — Klarheit & Produktgefühl
- Result-Erklärungen ausbauen (Gewinn-/Verlustursachen, Wettbewertung).
- Tooltips harmonisieren (konsequent nur mit Mehrwert).
- UI-Feedback komplettieren (Hover/Select/Confirm/Error/Transitions).

### Phase C — Readiness
- QA-Matrix auf Produktfluss fokussieren.
- Lokalisierungsabschluss inkl. String-Längen und Key-Completeness.
- Audio/VFX-Lücken schließen, Placeholder auf Slice-kritischen Screens entfernen.

## Definition of Done (nächster großer Meilenstein)
- Hauptmenü, Pause, Settings, Result, Victory, GameOver sind im aktiven Flow erreichbar und konsistent.
- Keine UI-Sackgassen; jede kritische Aktion hat bestätigten Rückweg.
- Sprachwechsel und Settings wirken sofort und persistieren.
- Run komplett spielbar mit verständlicher Ergebnislogik.
- Smoke- und Regression-Targets für Produktfluss sind grün.
- Slice ist mit einem frischen Spieler ohne Entwicklererklärung testbar.
