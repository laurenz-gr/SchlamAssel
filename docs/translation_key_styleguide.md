# Translation Key Styleguide

## Ziel
Konsistente, sprechende und scriptbare Translation-Keys für Godot.

## Namensschema
- Präfix pro Domäne:
  - `UI_*` für UI-Elemente und Tooltips
  - `HUD_*` für HUD-Texte
  - `RESULT_*` für Result-/Auswertungs-Texte
  - `END_*` für Endscreen
  - `EVENT_*` für Renn-Event-Announcements
  - `POST_MORTEM_*` für Diagnosetexte
  - `TRACK_*`, `TRAIT_*`, `ASSEL_*`, `UPGRADE_*`, `RELIC_*` für datengetriebte Inhalte

## Regeln
- Immer `UPPER_SNAKE_CASE`.
- Keys sind stabil; Textänderung erfolgt in der CSV, nicht im Key.
- Kein Duplikat-Key für identische Bedeutung.
- Keine Sprache im Key (`_DE`, `_EN`) kodieren.
- Keine technischen IDs als Anzeige-Key missbrauchen.

## Platzhalter
- Numerische und String-Platzhalter per `%`-Format:
  - `%d`, `%.1f`, `%s`
- Bei mehreren Werten Reihenfolge klar dokumentieren.
- Für statische Defaults eigene Keys ohne Platzhalter verwenden (z. B. `HUD_BUDGET_INITIAL`).

## Beispiele
- `UI_START_RUN`
- `UI_BETTING_ODDS_TEXT`
- `RESULT_PAYOUT`
- `TRACK_MOSS_OVAL_NAME`
- `TRAIT_MOOSLAEUFER_DESC`
- `ASSEL_KIES_KAETHE_STYLE`

## Nicht-Ziele
- Kommentare, Variablennamen und interne Debug-Strings müssen nicht zwingend lokalisiert sein.
- Event-IDs/Asset-IDs bleiben technisch und nicht übersetzt.

