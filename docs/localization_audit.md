# Localization Audit (`de`/`en`)

## Scope
Auditiert wurden sichtbare Texte in:
- UI-Szenen (`godot/scenes/ui`, `godot/scenes/meta`, `godot/scenes/race`)
- Laufzeit-Strings in Gameplay-Logik (`godot/scenes/main`, `godot/scripts/managers`)
- Datengetriebene Bezeichner/Beschreibungen (`godot/data/*.tres`)

## Gefundene Probleme (vor Migration)
- Hartkodierte sichtbare Strings in `.tscn` (Buttons, Labels, Titel).
- Hartkodierte sichtbare Strings in `.gd` (Tooltips, Resultattexte, HUD-Texte, Event-Ankündigungen).
- Daten-Resources mit Direkttexten statt Keys (Asseln/Traits/Tracks/Upgrades).
- Inkonsistente Umlaut-Schreibweisen im Code/Kommentaren (`gueltig`, `fuer`).

## Wichtige Fundstellen (repräsentativ)
- `godot/scenes/ui/pre_race_panel.gd` (Track-/Trait-/Detailtexte, Tooltips)
- `godot/scenes/ui/betting_panel.gd` (Tooltips, Quoten-Text)
- `godot/scenes/main/main.gd` (Result-Screen, Endscreen-Gründe)
- `godot/scripts/managers/race_simulator.gd` (Event-Announcements)
- `godot/scripts/managers/post_mortem.gd` (Diagnose-Texte)
- `godot/data/assels/*.tres`, `godot/data/traits/*.tres`, `godot/data/tracks/*.tres`, `godot/data/upgrades/*.tres`

## Maßnahmen
- Alle sichtbaren Texte auf Translation-Keys migriert.
- `de.po` und `en.po` vollständig ergänzt (Quelle/Sync über `translations.csv`).
- Sprachwahl im Titelmenü eingebaut + Persistenz implementiert.
- Umlaute/Sonderzeichen korrigiert (z. B. `gültig`, `für`, `ä/ö/ü/ß` in Übersetzungen).
- Post-Mortem von textbasiertem Event-Matching auf Event-Kinds umgestellt (lokalisierungsstabil).

## UTF-8- und Font-Check
- UTF-8-Decoding-Check der relevanten Dateien: **ohne Fehler**.
- Keine projektlokalen Font-Dateien (`.ttf/.otf/...`) gefunden.
- Theme (`godot/theme/game_ui_theme.tres`) setzt keine eigene Font-Datei; Godot-Standardfont wird genutzt (unterstützt benötigte lateinische Zeichen inkl. Umlauten/ß).

## Layout-/UI-Check (`de` und `en`)
Geprüfte kritische Bereiche: Titel, Pre-Race, Betting, Stable, Shop, Result, Endscreen, HUD.

Durchgeführte Härtungen:
- Mehrzeilige Titel/Hinweise auf `autowrap_mode` gesetzt (Title/Pre-Race/Betting/Stable/Shop/Result).
- Primäre Aktions-Buttons auf horizontales Expand/Fit gesetzt (Title/Pre-Race/Betting/Stable/Result/Endscreen).
- Quotenblock in Betting (`Odds`) mit höherer Mindesthöhe versehen (152 px statt 120 px).
- Dynamisches Platz-Label im Betting zeigt sprachabhängig `Top %d`.

Beobachtung:
- Der HUD-Bereich bleibt der engste Bereich bei sehr langen Tracknamen; aktuell durch Expand auf Track-Label stabil, sollte aber bei neuen, deutlich längeren Namen erneut geprüft werden.

## Offene Restpunkte
- Debug-/Dev-Ausgaben (`godot/scripts/dev/*`) sind nicht vollständig lokalisiert (nicht spieler-sichtbar).
- Für größere Sprachen mit längeren Strings sollte ein zusätzlicher visueller QA-Pass im laufenden Spiel erfolgen.

