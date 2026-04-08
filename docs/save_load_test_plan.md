# Save-/Load-Testplan

## Scope

Relevante Persistenz im aktuellen Stand:

- `GameState` Preferences (`user://settings.cfg`, Locale)
- `GameState` Profil (`user://profile.cfg`, Stats/Unlocks/History)

## Kernziele

- Keine Datenkorruption bei fehlerhaften Dateien.
- Robuste Defaults bei fehlenden/alten Feldern.
- Stabile Persistenz von Unlocks und Spracheinstellungen.
- Vorhersehbares Verhalten bei kaputten Inputs.

## Testmatrix

### A. Initialzustand

- Datei fehlt -> Defaults werden gesetzt und speicherbar.
- Leere Datei -> fallback auf Defaults.

### B. Version/Schema

- Legacy-Daten ohne neue Felder -> fehlende Felder werden ergaenzt.
- Zusaetzliche unbekannte Felder -> werden ignoriert, kein Crash.

### C. Korruption

- Falscher Datentyp fuer `meta.data` -> reset auf Defaults.
- Teilkorruption in `history` -> gueltige Eintraege bleiben erhalten.

### D. Korrekte Persistenz

- `set_locale_and_save("de"/"en")` bleibt nach Neustart erhalten.
- Unlocks nach `register_run_result` bleiben gespeichert.
- History respektiert `PROFILE_HISTORY_LIMIT`.

## Determinismus und Isolation

- Tests nutzen dedizierten Testpfad statt produktiver User-Daten.
- Vor jedem Test: Datei-Setup explizit.
- Nach jedem Test: Cleanup.

## Regressionsfaelle (Pflicht)

- Korruptes Profil nach gueltigem Lauf darf keine invaliden Unlock-Arrays hinterlassen.
- Doppelte Unlock-Eintraege duerfen nie persistiert werden.
- Locale-Fallback darf nicht auf unsupported Wert stehen bleiben.
