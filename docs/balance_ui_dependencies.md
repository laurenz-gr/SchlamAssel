# Balance-Fixes — UI-Abhängigkeiten

Balance-Änderungen an Quoten, Payouts oder Risiko erfordern oft **sichtbare** Erklärung, damit Fairness nicht nur „im Code“ existiert.

## Quoten & Ergebnis

| Balance-Änderung | UI-Bedarf |
|------------------|-----------|
| Neue Overround / Place-Formel | `RESULT_PAYOUT`, Breakdown-Zeilen prüfen; ggf. „Hausanteil“-Hinweis optional |
| Außenseiter-Multiplikator | Betting-Panel: Hinweiszeile `UI_BETTING_OUTSIDER_ODDS_ACTIVE` wenn `win_p < 0.2` (umgesetzt) |
| Druck bei Risk-Wetten | Druck-Anzeige nach Extra-Bet; kurze Warnung |
| Race-Risk mit Index | Track-Preview: `TRACK_PREVIEW_ODDS_SPREAD_HINT` ab `race_index >= 1` (umgesetzt) |

## Erklärbarkeit

- `OddsCalculator.explain_odds` / Fit-Tiers — bei Änderung der Schwellen (`presentation_*_key`) **Tooltips** und Pre-Race-Texte synchronisieren.
- Result-„Warum“ (`result_why_paragraph`) — wenn neue Event-Typen: `_result_why_first_event_label` erweitern.

## Stake-Limits

- Wenn Caps eingeführt werden: **Disabled-State** + Kurzgrund für Button, nicht nur stilles Grau.

## HUD

- Budget-Risk-Label (`_risk_label_from_budget`) — Schwellen an neue Startbudgets anpassen.

## Verwandte Inventare

- `docs/ui_text_keys.md`
- `docs/ui_tooltip_system.md`
