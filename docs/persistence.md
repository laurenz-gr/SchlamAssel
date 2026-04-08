# Persistenz (Slice 02)

## Ziel
Lokale, robuste Persistenz für Meta-Daten und Einstellungen.

## Trennung Runtime vs Persistenz
- **Runtime-State:** `RunState` (nur aktueller Run, keine Dateiverantwortung)
- **Persistenz-State:** `GameState`
  - `user://settings.cfg` (Locale)
  - `user://profile.cfg` (Meta-Progression, Stats, History)

## Profilstruktur
In `profile.cfg` unter `meta/data`:
- `version`
- `stats` (Dictionary)
- `unlocks` (Dictionary mit `PackedStringArray`s)
- `history` (Array aus Dictionaries)

## Fehlertoleranz
- Bei fehlender Datei: Defaults initialisieren + speichern.
- Bei ungültigem Format: Warnung, Defaults laden, neues Profil schreiben.
- Unlock-Arrays werden gegen erlaubte Schlüssel sanitisiert.

## Schreibzeitpunkte
- Profil wird bei `register_run_result(...)` aktualisiert und sofort gespeichert.
- Einstellungen werden separat bei Sprachwechsel gespeichert.

## Bewusste Grenzen
- Kein "Resume mitten im Run".
- Kein Savegame-Snapshot pro Rennen.
- Kein Konfliktmanagement über mehrere Geräte/Cloud.
