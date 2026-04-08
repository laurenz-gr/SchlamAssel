# Balance-Fixes — Lokalisierung

Alle nutzersichtbaren Texte über **Gettext**; neue oder geänderte Keys in `godot/locale/` pflegen.

## Typische neue Keys bei Balance-Änderungen

| Thema | Beispiel-Key-Muster | Hinweis |
|-------|---------------------|--------|
| Fit-Tier-Schwellen | `RACE_COPY_FIT_*` | Nur bei Änderung der Schwellen in `OddsCalculator.presentation_track_fit_tier_key` |
| Varianz-Stufe | `RACE_COPY_VAR_*` | `presentation_variance_risk_key` |
| Chance-Bucket | `RACE_COPY_CHANCE_*` | `presentation_win_chance_bucket_key` |
| Training-Stufe | `RACE_COPY_TRAINING_*` | `presentation_training_tier_key` |
| Trait-Impact | `RACE_COPY_TRAIT_*` | `presentation_trait_impact_key` |
| Ergebnis-Why | `RESULT_WHY_*`, `ODDS_EXPLAIN_QUAL_LINE` | Zeilenumbrüche in `.po` als `\n` (ein Backslash) |

## Regeln (Projekt)

- Kein `§` in UI-Text.
- Knappe Labels, keine Romane in Footern (siehe `AGENTS.md`).

## QA

- Nach Balance-Pass: Sprachwechsel DE/EN und **mindestens einen** kompletten Run mit neuen Texten.
