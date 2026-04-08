# Race Readability (Lesbarkeit im Rennen)

## Prinzipien

- **Keine** dauerhafte Anzeige von Fit/Trait/Training als Rohzahlen im Hauptbild.
- Stattdessen: **Status-Chip** (Platz), **Event-Feed** (letzte Momente, BBCode-farbig), kurze Trigger-Labels (`UI_RACE_EVENT_KIND`).

## Umsetzung

| Element | Pfad / Signal |
|---------|----------------|
| Platz / Status | `UiRaceStatusChip` — Text aus `UI_RACE_STATUS_LIVE` |
| Feed | `UiRaceEventFeed` — `RaceScreen` hängt Announcements + Event-Kinds ein |
| Simulation | `RaceSimulator.positions_updated` → `race_scene.gd` verschiebt Sprites |

## Text-Pipeline

- **Announcement** (Simulator) → Rohzeile → optional noch zu „Spielsprache“ mappen (später über `race_text_manifest.json`).
- **Event kind** (`drop`, `heat`, …) → `UI_RACE_EVENT_KIND` mit lokalisiertem Trigger-Namen.

## Noch offen

- Strikte 1:1-Zuordnung Event→Icon/Chip (siehe `data/race_vfx_manifest.json`).
- Reduktion der Log-Zeilen auf max. 5–6 harte „Storybeats“ pro Rennen.
