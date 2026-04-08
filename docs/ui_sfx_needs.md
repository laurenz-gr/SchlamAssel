# UI SFX Needs

## Ziel
Klare Rueckmeldung fuer Auswahl, Risiko, Bestaetigung und Fehler ohne Audio-Spam.

| UI-Element | Neue SFX | Ausloeser | Prioritaet | Aufwand |
|---|---|---|---|---|
| `main_hud` | `sfx_ui_budget_tick`, `sfx_ui_risk_warning` | Budgetdelta, Risikoanstieg | must_have | S |
| `pre_race_panel` | `sfx_ui_assel_hover`, `sfx_ui_assel_select` | Hover/Select in Liste | must_have | S |
| `betting_panel` | `sfx_ui_bet_adjust`, `sfx_ui_bet_invalid`, `sfx_ui_bet_commit` | Stake aendern, invalid, bestaetigen | must_have | M |
| `race_overlay` | `sfx_ui_trigger_ping`, `sfx_ui_position_shift` | Trigger erscheint, Platzwechsel | should_have | M |
| `result_panel` | `sfx_ui_result_reveal`, `sfx_ui_payout_countup` | Ergebnisaufbau, Countup | must_have | S |
| `shop_panel` | `sfx_ui_shop_hover`, `sfx_ui_shop_pick` | Angebotsvergleich, Auswahl | must_have | S |
| `unlock_panel` | `sfx_ui_unlock_ping`, `sfx_ui_unlock_claim` | Reveal, Claim | should_have | S |
| `meta_progression_panel` | `sfx_ui_tab_switch_soft` | Tabwechsel | should_have | S |
| `settings_panel` | `sfx_ui_toggle_soft`, `sfx_ui_apply` | Toggle, Apply | should_have | S |
| `tooltip_panel` | optional: `sfx_ui_tooltip_pop_soft` | nur context_help | later | S |

## SFX-Regeln
- Hover-SFX mit Cooldown (>= 120ms).
- Error-SFX klar unterscheidbar von Confirm.
- Nie mehr als 2 UI-SFX gleichzeitig triggern.
