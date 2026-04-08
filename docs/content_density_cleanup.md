# Content Density Cleanup

## Problem

- `OddsCalculator.pre_race_details_bb` bündelt Name, Art, Beschreibung, Fit-Tier, Chance-Bucket **und** alle Trait-Zeilen — hohe Dichte, Scroll in `DetailsLabel`.
- `explain_odds` kombiniert vier qualitative Teile in **einer** Zeile (`ODDS_EXPLAIN_QUAL_LINE`) — im Odds-Panel als Titel wiederholt.
- Shop: Name + Beschreibung + Kategorie in einem Label — keine Priorisierung.

## Ziele

- **Primär**: Was für die **nächste Entscheidung** nötig ist (welche Assel, ob Wette Sinn ergibt).
- **Sekundär**: Stimmung, Kurzbeschreibung, eine Trait-Kernaussage.
- **Tertiär**: Volltext, Zahlen-Details, Debug — Tooltip / Expand / „Details“.

## Konkrete Reduktionen (Inhalt)

| Quelle | Maßnahme |
|--------|----------|
| `UI_PRE_RACE_DETAILS_QUAL` | Splitten: Kurzversion (3–4 Zeilen) + Rest Tooltip |
| Trait-Block | Nur **erstes** Trait sichtbar; weitere „+2 Traits“ → Klick |
| `ODDS_EXPLAIN_QUAL_LINE` | Nicht im Panel-Titel; stattdessen 2 Chips: „Strecke“, „Form“ |
| Shop-Beschreibung | Erste 120 Zeichen + „…“ oder Tooltip |

## Ton

- Qualitative Formulierungen nutzen (siehe `docs/stat_visibility_rules.md`).
- Weniger Systemlabels („Training-Stufe T2“) ohne Kontext — in Spielbegriffe übersetzen.

## Lokalisierung

- Kürzere `msgstr` bevorzugen; keine Info-Verdopplung DE/EN in zwei aufeinanderfolgenden Sätzen.
