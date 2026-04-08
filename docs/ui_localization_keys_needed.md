# UI Localization Keys Needed

## Neue Key-Gruppen
- `UI_PHASE_*` (State-Titel/Kontext)
- `UI_ACTION_*` (Buttons/CTAs)
- `UI_STATUS_*` (Warnung/Info/Erfolg)
- `UI_RACE_*` (Race Overlay)
- `UI_RESULT_*` (Result-Struktur)
- `UI_SHOP_*` (Vergleich, Synergie, Kostenhinweise)
- `UI_META_*` (Progression)
- `TOOLTIP_*` (basic/extended/system)

## Beispiel-Keys pro Panel
### main_hud
- `UI_HUD_BUDGET`
- `UI_HUD_RACE_INDEX`
- `UI_HUD_TRACK_CONDITION`
- `UI_HUD_RISK_LEVEL`

### pre_race_panel
- `UI_PRE_RACE_TITLE`
- `UI_PRE_RACE_TRACK_BLOCK`
- `UI_PRE_RACE_PARTICIPANTS`
- `UI_PRE_RACE_CONTINUE_BETTING`

### betting_panel
- `UI_BETTING_TITLE`
- `UI_BETTING_WIN`
- `UI_BETTING_PLACE`
- `UI_BETTING_TOTAL_STAKE`
- `UI_BETTING_CONFIRM`
- `UI_BETTING_INVALID_BUDGET`

### race_overlay
- `UI_RACE_OVERLAY_TITLE`
- `UI_RACE_OVERLAY_POSITION`
- `UI_RACE_OVERLAY_TRIGGER_ACTIVE`
- `UI_RACE_OVERLAY_MINI_LOG`

### result_panel
- `UI_RESULT_TITLE_WIN`
- `UI_RESULT_TITLE_LOSS`
- `UI_RESULT_PAYOUT_LINE`
- `UI_RESULT_REASON_HEADER`
- `UI_RESULT_NEXT_STEP`

### shop_panel
- `UI_SHOP_TITLE`
- `UI_SHOP_COMPARE_HEADER`
- `UI_SHOP_SYNERGY_LABEL`
- `UI_SHOP_PICK`

### unlock/meta/run_summary
- `UI_UNLOCK_TITLE`
- `UI_UNLOCK_NEW`
- `UI_META_TITLE`
- `UI_META_PROGRESS_NEXT`
- `UI_RUN_SUMMARY_TITLE`
- `UI_RUN_SUMMARY_CAUSES`

### settings
- `UI_SETTINGS_TITLE`
- `UI_SETTINGS_LANGUAGE`
- `UI_SETTINGS_REDUCE_MOTION`
- `UI_SETTINGS_APPLY`

## Tooltip-Key-Beispiele
- `TOOLTIP_TRAIT_*`
- `TOOLTIP_RELIC_*`
- `TOOLTIP_BET_*`
- `TOOLTIP_TRACKMOD_*`
- `TOOLTIP_SYSTEM_ODDS_EXPLAIN`
- `TOOLTIP_SYSTEM_RISK_EXPLAIN`

## Priorisierung
1. must_have: HUD, PreRace, Betting, Result, Shop, Basis-Tooltips
2. should_have: Unlock, Meta, Run Summary
3. later: tiefe Codex-/Historie-Texte
