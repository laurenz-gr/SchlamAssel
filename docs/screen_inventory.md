# Screen Inventory (Produktsicht)

## Einstieg / Außenhülle
- `TitleScreen` (`godot/ui/screens/title_screen.tscn`): vorhanden, aber ohne Credits/Version/Quit.
- `MainMenuScreen` (`godot/ui/screens/main_menu_screen.tscn`): vorhanden, aber ohne Continue/Credits/Quit.
- Splash/Boot: fehlt, optional für Slice.

## In-Run
- `PreRaceScreen`: vorhanden (Betting-Bereich integriert, aktuell sehr reduziert).
- `RaceScreen`: vorhanden.
- `ResultScreen`: vorhanden.
- `ShopScreen`: vorhanden.
- `RunSummaryScreen`: fehlt (separat oder als Result-Subpanel).

## System-Screens
- `SettingsScreen`: vorhanden (Sprache ok; Audio/UI-Scale noch ohne Wirkung).
- `PauseScreen`: fehlt (slice-kritisch).
- Confirm-Dialog: fehlt als zentrales System.
- Tooltip/Toast: vorhanden (`TooltipManager`, `NotificationManager`).
- Unlock/Meta: vorhanden (`MetaScreen`, `UnlockPopup` im `ui/`-Stack aktuell ungenutzt).
- VictoryScreen: fehlt im aktiven Flow.
- GameOverScreen: fehlt im aktiven Flow (Legacy-Szene vorhanden).

## Rückkehr / Wiederholung
- Restart/Retry: nicht als dedizierte UI im aktiven Flow.
- Zurück ins Hauptmenü: nur indirekt über Meta möglich.
- Continue/Resume Run: nicht vorhanden (auch keine Mid-Run-Save-Semantik).

## Zusammenlegungsempfehlungen
- `Result + RunSummary` als ein Screen mit zwei Blöcken (kurz + detailliert).
- `Victory/GameOver` getrennt beibehalten (klare Emotionalität), aber gemeinsame Basiskomponente.

## Overlay/Modal-Empfehlungen
- Modal: Confirm-Dialog, Unlock-Popup, Quit-Run.
- Overlay: Tooltip, Toast, kleine Kontext-Hinweise.
- Exklusiv-Screens: Title, Main Menu, PreRace, Race, Result, Shop, Meta, Settings, Pause, Endscreens.
