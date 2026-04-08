# Pre-Race Simplification

## Umsetzung (Stand Code)

- `DetailsLabel`: Kurzform `pre_race_details_short_bb` + Tooltip mit Plaintext-Volltext (`bbcode_to_plain`); Keys u. a. `UI_PRE_RACE_DETAILS_SHORT`, `UI_PRE_RACE_DETAILS_TOOLTIP_HINT`, `UI_ODDS_PREVIEW_COMPACT` (siehe `odds_calculator.gd`, `pre_race_screen.gd` / `.tscn`).
- Kein Scroll-Pflicht im Standard-Fluss für die Details-Zeile (`fit_content`, Layout angepasst).

## Ist (Layout, weiterhin)

- `HeaderBar` + `HBox` mit **LeftColumn** (Track + Roster), **MiddleColumn** (`DetailsLabel` + `TraitsFlow`), **RightColumn** (`OddsPanel` + `BetButton`).
- Vollständige BBCode-Details stehen weiterhin für Tooltips / erweiterte Texte zur Verfügung (`pre_race_details_bb` wo nötig).

## Ziele

1. **Strecke kompakt**: Name, 1 Zeile Stimmung, 2 Tags (Oberfläche, Kurven) — kein Essay.
2. **Teilnehmer**: Klickbare Karten mit **klarer** Markierung; optional größeres Preview der gewählten Assel neben dem Roster.
3. **Gewählte Assel im Fokus**: Großer Name + Sprite + **ein** Trait-Highlight.
4. **Wichtig sichtbar**: Dezimalquoten oder „Gewinn / Platz“ klar getrennt; **eine** qualitative Einschätzung (nicht vier in einem String).
5. **Tiefe**: Volle Trait-Texte, Lore → Tooltip oder „Details öffnen“.

## Code-Anker für Änderungen

- `godot/ui/screens/pre_race_screen.gd` — `_refresh_selected_panels`, Aufteilung statt ein Block-String.
- `godot/scripts/managers/odds_calculator.gd` — neue Kurzfunktionen z. B. `pre_race_hero_line_bb`, `pre_race_trait_summary_short` oder getrennte Übersetzungs-Keys.
- `godot/ui/components/track_preview_panel.tscn` — Textmenge in `Desc` begrenzen.

## UI-Struktur-Vorschlag

| Bereich | Inhalt |
|---------|--------|
| Oben | Nur Titel-Zeile / kein voller Header-Budget wenn redundant |
| Haupt 2-Spalten | Links: Track-Chip + Roster-Grid; Rechts: **Hero-Assel** + CTA |
| Unten / Seite | Odds als **Zahlenfeld** + 2 Qualitäts-Chips; Bet-Button |

Entfernen oder verschieben:

- Lange `localized_description()` der Assel aus dem Primärfluss.
- Wiederholung von Fit/Trait zwischen Details und `explain_odds`.

## Scroll

- `DetailsLabel`: `scroll_active` **aus** für Standardpfad — Höhe dynamisch oder Text kürzer (siehe `docs/scroll_and_overflow_rules.md`).
