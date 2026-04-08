# Race-Presentation-Überarbeitung

## Audit: größte Probleme (vorher)

1. **Pre-Race**: Nur eine Assel-Karte sichtbar, kein echtes „Starting Grid“ — Auswahl fühlte sich wie ein Stat-Screen an (SPD/ACC als Klartext).
2. **Quoten-Erklärung**: `ODDS_EXPLAIN_LINE` mit Fit/Trait/Training/Variance als Rohzahlen — wirkte wie Debug/AI-Output.
3. **Rennphase**: Side-on-`RaceScene` war im UI zwar eingebettet, aber visuell leicht untergewichtig; Status/Event-Log nicht als klare „Spectatorship“-Schicht modelliert.
4. **Ergebnis**: Fokus auf Tabellen/Prozenten statt narrativem Abschluss; wenig „das hast du eben gesehen“.

## Kleinste starke Verbesserung (Minimalversion)

- **Startaufstellung** mit allen Asseln (Karten, Klick = Wette/Fokus), sichtbare „Deine Wahl“-Markierung.
- **Höheres, klareres Race-Viewport** + Status-Chip + Event-Feed-Komponente.
- **Qualitative Copy** statt vier Rohzahlen in Quoten/Erklärung (`RacePresentationCopy` + neue Übersetzungskeys).
- **Ergebnis**: Kurze Finish-Summary-Karte (Sieger, Ticket, Platz, Auszahlung in Spielsprache).
- **Deterministische Varianz**: Renn-Seed aus `RunState.rng` statt fester `0`.

## Empfohlener Gesamtplan

| Phase | Inhalt |
|--------|--------|
| A (erledigt / teils) | Copy-Layer, Pre-Race-Roster, Track-Preview-Tags, Result-Summary, Renn-Seed |
| B (Code) | `RaceSimulator`: `PHASE_ARMED/COUNTDOWN/RACING/FINISHED` + Signal `race_phase_changed`; UI ruft `enter_countdown_phase()` vor 3-2-1 |
| C (Code) | `RaceScene` `TrackPan`: sanftes Follow (Mischung Spieler/Leader, Export `follow_*`) |
| D (Code) | `RacerAsselView`: Hit/Special-Zeilen des Master-Sheets bei Mid-Events gezielt pro Lane |

## Priorisierung

### Must-have (sofort)

- Sichtbare Asseln vor dem Start + bewusste Auswahl — **High impact / medium cost** (jetzt umgesetzt).
- Sichtbares Rennen mit Positionsupdate aus der Simulation — **High impact / low cost** (bestand, Layout verstärkt).
- Keine Roh-Formel im Hauptfluss — **High impact / low cost** (Copy-Refactor).

### Sehr sinnvoll danach

- Start-Inszenierung 3-2-1, Finish-Sting — **High impact / medium cost**.
- Überhol-/Lead-Change-Mikrofeedback (SFX + kurzer Text) — **High impact / medium cost**.

### Später / Polishing

- Voll animierte Lane-Decor, komplexe Kamera — **High impact / high cost**.

## Done-Kriterien (Definition of Done)

- [x] Asseln vor dem Rennen sichtbar; Auswahl/Fokus möglich.
- [x] Rennen wird im `RaceScene` mit Sprite-Bewegung ausgespielt (Simulation `positions_updated` → X-Position).
- [x] Roh-Debug-Zeilen in Quoten-Erklärung durch qualitative Kategorien ersetzt (Details optional im Tooltip).
- [x] Result-Screen mit verständlicher Kurz-Zusammenfassung (FinishSummaryCard).
- [ ] Audio/VFX voll nach Manifest befüllt (siehe `data/race_audio_manifest.json` / `race_vfx_manifest.json`).
- [ ] Optional: Debug-Modus für exakte Zahlen.

## Assets / Text / SFX / VFX (Sammelliste)

Siehe: `data/race_text_manifest.json`, `data/race_audio_manifest.json`, `data/race_vfx_manifest.json` und die Detail-Dokumente `docs/race_audio_needs.md`, `docs/race_vfx_needs.md`, `docs/race_ui_text_rewrite.md`, `docs/race_localization_needs.md`.
