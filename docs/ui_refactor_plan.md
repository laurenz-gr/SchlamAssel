# UI Refactor Plan (Godot 4)

## Ziel
Modulare, lokalisierbare, theme-basierte UI-Architektur unter `godot/ui/` mit klaren Screen- und Overlay-Flows.

## Implementierungsreihenfolge
1. Theme-Grundlage (`ui/theme/*`, `main_theme.tres`)
2. `gui_manager` + `ui_router`
3. Kernkomponenten (`header_bar`, `footer_action_bar`, `tooltip_panel`, `notification_toast`)
4. `pre_race_screen`
5. `result_screen`
6. `shop_screen`
7. `settings_screen` + Locale-Hooks
8. `meta_screen`
9. QA und Legacy-Markierung

## UI-State-Flow
`Title -> Main Menu -> Pre-Race -> Race -> Result -> Shop -> (Pre-Race...) -> Meta/Settings -> Game Over/Victory`

## Overlay-Regeln
- Exklusiv: alle Screens in `ScreenLayer`
- Parallel: Tooltip, Toast
- Modal: Unlock-Popup
