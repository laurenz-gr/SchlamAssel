# Glue Systems

## 1) Scene-/State-Routing
- Aktuell: `UiRouter` für Exklusiv-Screens.
- Soll: Router + zentraler `ModalManager` + klarer `PauseController`.

## 2) Transition-Logik
- Aktuell: im aktiven `ui/`-Stack keine standardisierten Fades.
- Soll: einheitliche Ein-/Ausblendung bei Screenwechsel, optional ohne Fade für schnelle Menüs.

## 3) Modal-Handling
- Aktuell: verstreut (Footer, Popup, Legacy-Modal-Stack).
- Soll: zentrale API:
  - `open_confirm(payload)`
  - `open_unlock(payload)`
  - `close_top_modal()`

## 4) Notification/Tooltip
- Vorhanden: `NotificationManager`, `TooltipManager`.
- Soll: einheitliche Aufrufkonventionen (Key-basiert, Priorität, Auto-Close-Regeln).

## 5) Confirm-/Cancel-Flows
- Verpflichtend für:
  - Run aufgeben
  - Rückkehr ins Hauptmenü aus Run
  - Neuer Run trotz aktivem Resume-State

## 6) Lade-/Initialisierungslogik
- Beim Boot:
  - Settings laden
  - Locale anwenden
  - Audio-/UI-Scale anwenden
  - Erst dann Title rendern

## 7) Fehler-/Fallback-Glue
- Fallback-UI bei leeren Shop-Angeboten.
- Fallback-Text bei fehlenden Translation Keys.
- Fallback-SFX/VFX darf nicht still scheitern (Toast/Warnung im Dev-Build).
