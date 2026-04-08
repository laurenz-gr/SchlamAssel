# UI VFX Needs

## Ziel
VFX unterstuetzen Lesbarkeit und Feedback, dominieren aber nie die Information.

| UI-Element | Neue VFX | Zweck | Prioritaet | Aufwand |
|---|---|---|---|---|
| `main_hud` | `vfx_ui_budget_glow`, `vfx_ui_risk_pulse` | Budgetaenderung, Risiko telegraphen | must_have | S |
| `pre_race_panel` | `vfx_ui_selection_ring_soft` | klare Auswahl | must_have | S |
| `betting_panel` | `vfx_ui_odds_delta_flash`, `vfx_ui_invalid_shake` | Quotenveraenderung, Fehler | must_have | M |
| `race_overlay` | `vfx_ui_trigger_stamp`, `vfx_ui_rank_swap_blip` | Trigger/Platzwechsel lesbar machen | should_have | M |
| `result_panel` | `vfx_ui_result_stamp_win/loss`, `vfx_ui_payout_spark` | Outcome + Reward-Feedback | must_have | S |
| `shop_panel` | `vfx_ui_card_focus_soft`, `vfx_ui_pick_confirm` | Compare + Auswahl | should_have | S |
| `unlock_panel` | `vfx_ui_unlock_reveal`, `vfx_ui_unlock_claim` | Fortschrittsmoment | should_have | M |
| `meta_progression_panel` | `vfx_ui_node_unlock_ping` | Meilenstein sichtbar | should_have | S |
| `tooltip_panel` | keine Pflicht-VFX | Ruhe bewahren | must_have | S |

## VFX-Regeln
- Dauer meist 120-350ms.
- Kein Fullscreen-Flash fuer normale UI-Aktionen.
- Reduce-Motion-Setting schaltet non-essential VFX aus.
