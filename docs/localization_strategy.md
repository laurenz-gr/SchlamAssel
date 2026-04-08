# Lokalisierungsstrategie (Godot 4)

## Entscheidung
Wir verwenden **gettext/PO** mit Godot 4 (`godot/localization/de.po`, `godot/localization/en.po`) auf Basis stabiler Translation-Keys.

### Kurzbegründung
- PO-Dateien werden von Godot zuverlässig direkt geladen (auch in Headless-/Testläufen).
- Das Format ist robust für spätere Übersetzungs-Workflows (CAT-Tools, externe Übersetzung).
- Keys bleiben stabil, Übersetzungen bleiben pro Sprache getrennt und diff-freundlich.

## Architektur
- **Übersetzungen:** `godot/localization/de.po`, `godot/localization/en.po`
- **Quelle für Pflege/Sync:** `godot/localization/translations.csv` (Key-Matrix)
- **Projektbindung:** `godot/project.godot` unter `[internationalization]`
- **Locale-Codes:** `de`, `en`
- **Persistenz der Sprachwahl:** `GameState` via `user://settings.cfg`
- **Startverhalten:**
  1. gespeicherte Sprache,
  2. sonst Systemsprache (wenn `de` oder `en`),
  3. sonst Fallback `de`.

## Key-basierte Lokalisierung
- UI-Texte in `.tscn` nutzen Keys statt Direkttext.
- Runtime-Texte in `.gd` nutzen `tr("KEY")`.
- Daten-Resources (`assel_name`, `track_name`, `description`, etc.) enthalten ebenfalls Keys.
- Datenklassen liefern lokalisierte Getter (`localized_*`), damit Anzeige-Code keine Direkttexte verwendet.

## Dynamische Texte
- Platzhalter-basierte Keys, z. B.:
  - `HUD_BUDGET` -> `Budget: %d 🪙`
  - `HUD_RACE_INFO` -> `Rennen %d / %d`
  - `UI_BETTING_PLACE_BET` -> `Platz (Top %d)`
  - `RESULT_PAYOUT` -> `Auszahlung ... (Einsatz war %d)`

## Erweiterbarkeit
- Neue Sprache = neue CSV-Spalte (z. B. `fr`).
- Keine Script-Änderungen nötig, solange Keys stabil bleiben.
- Key-Namensschema ist domänenbasiert (`UI_*`, `RESULT_*`, `TRACK_*`, `TRAIT_*`, `ASSEL_*`, `UPGRADE_*`, `RELIC_*`).

