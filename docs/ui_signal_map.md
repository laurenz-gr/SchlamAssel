# UI Signal Map

## Router / Manager
- `UiRouter.screen_changed(screen_id)`
- `UiRouter.overlay_changed(overlay_id, visible)`
- `ThemeManager.language_changed(locale)`

## Screens
- `title_screen.start_requested`
- `main_menu_screen.new_run_requested`
- `pre_race_screen.start_race_requested(payload)`
- `result_screen.continue_requested`
- `settings_screen.language_changed(locale)`
- `settings_screen.closed`

## Komponenten
- `assel_card.selected(payload)`
- `trait_chip.clicked(payload)`
- `relic_card.selected(payload)`
- `bet_button.bet_pressed(payload)`
- `unlock_popup.accepted`
