# UI Asset Needs

## Scope
Produktion fuer die neue UI-Basis mit Fokus auf Lesbarkeit, States und modulare Panels.

| UI-Element | Neue Assets | Neue Zustaende | Neue Tooltips | Prioritaet | Aufwand |
|---|---|---|---|---|---|
| `gui_manager` | keine visuellen Assets | layer-debug-overlay | nein | must_have | S |
| `main_hud` | budget icon set, risk badge, event ticker bg | normal, warning, critical | ja | must_have | M |
| `pre_race_panel` | participant card frame, track condition icons | hover, selected, locked | ja | must_have | M |
| `betting_panel` | bet card templates, odds delta arrows | valid, invalid, confirm-ready | ja | must_have | L |
| `race_overlay` | compact placement chips, trigger marker icons | calm, active-event, danger | ja | must_have | M |
| `result_panel` | result summary blocks, factor bars | win, loss, neutral | ja | must_have | M |
| `shop_panel` | upgrade rarity card borders, compare marker | affordable, unaffordable, selected | ja | must_have | M |
| `unlock_panel` | unlock reveal frame, category badge set | hidden, reveal, claimed | ja | should_have | M |
| `run_summary_panel` | timeline strip, run stat chips | compact, expanded | ja | should_have | M |
| `meta_progression_panel` | tab icons, milestone nodes | locked, unlocked, active-track | ja | should_have | L |
| `settings_panel` | toggle sprites, slider caps, focus ring | default, focused, changed | nein | should_have | S |
| `tooltip_panel` | tooltip backplates (basic/extended/system) | small, medium, large | n/a | must_have | S |

## Kritische Asset-Reihenfolge
1. `main_hud`, `pre_race_panel`, `betting_panel`
2. `race_overlay`, `result_panel`, `tooltip_panel`
3. `shop_panel`, `unlock_panel`
4. `run_summary_panel`, `meta_progression_panel`, `settings_panel`
