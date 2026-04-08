# UX Notes (Slice 02)

## Verbesserungen für Erklärbarkeit

### Tooltips
- Zusätzliche Tooltips in `PreRacePanel`:
  - Assel-Details
  - Track-Info-Box

### Wett-Transparenz
- Wett-UI enthält jetzt eine Quoten-Erklärzeile:
  - Fit-Beitrag
  - Trait-Beitrag
  - Trainingsbeitrag
  - Varianz-Hinweis

### Ergebnis-Transparenz
- Ergebnisansicht hat neue Blöcke:
  - **Event-Folgen** (welches Event, welche direkten Effekte)
  - **Warum gewonnen/verloren** (Siegwahrscheinlichkeit + Track-Fit-Hinweis)

### Meta-Sichtbarkeit
- Titelbildschirm zeigt:
  - Meta-Summary
  - Unlock-Fortschritt
  - kurze Run-Historie
- Endscreen zeigt zusätzlich die letzten Runs und neue Unlocks.

### UI-Refactor-Flow (`ui/gui_manager.tscn`)
- **Ergebnis-Screen:** zwei scrollbare Rich-Text-Spalten – links Kurzfassung (Kopfzeile, Liste, Wetten), rechts Einordnung (Quotenfaktoren, Siegchance/Track-Fit, max. 2 Post-Mortem-Zeilen).
- **Titel & Hauptmenü:** dezente `MetaStrip`-Zeile unter dem Untertitel bzw. unter der Kopfzeile (Meta-Summary + Unlocks bzw. letzter Run), Tooltip erklärt die Speicherung.

## Bekannte UX-Limits (für spätere Slices)
- Kein dedizierter Statistik-/Meta-Screen, nur kompakte Textdarstellung.
- Quoten-Erklärung ist textbasiert, noch ohne visuelle Balken/Heatmap.
- Event-Effekte sind lesbar, aber noch nicht als Timeline visualisiert.
