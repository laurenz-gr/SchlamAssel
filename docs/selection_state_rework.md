# Selection State Rework

## Ist-Zustand (relevant)

- **Shop**: `UiRelicCard` / `UiRewardCard` — Klick wählt Slot (`_commit_pick`), aber **kein** visuelles `selected`-Styling in der Szene/Theme.
- **Pre-Race Roster**: `set_highlight_only` im Code — muss mit klarem Rahmen/Farbe verbunden sein (siehe `pre_race_roster_panel.gd`).
- **Buttons**: Theme hat normal/hover/pressed/disabled — ok; Fokus nutzt Hover-Style (`Button/styles/focus` = hover in `game_ui_theme.tres`).

## Ziel-Zustände (Pflicht)

| Zustand | Shop-Karte | Assel-Roster | Menü-Button |
|---------|------------|--------------|-------------|
| normal | PanelCard | Grid-Cell | Button normal |
| hover | heller Rand / leichte Y-Offset | Hover-Outline | Button hover |
| pressed | kurz dunkler | — | pressed |
| **selected** | **eindeutiger Gold-Rand + evtl. Glow** | **Füllung + Marker** | — |
| disabled | grau, kein Cursor | ausgegraut | disabled |
| focus (Tastatur) | focus_rect sichtbar | focus auf Zelle | focus ≠ nur hover |
| recommended | kleines „!“-Badge / grüner Dot | optional „Tipp“-Badge | — |
| rare/special | Rarity-Farbe / Icon | — | — |

## Implementierungs-Hinweise (Godot)

- **Theme-Type-Variationen**: `PanelCardSelected`, `PanelCardHover` statt Runtime-`modulate` (vermeidet „grau-waschen“).
- **State-Sync**: `shop_screen.gd` nach `_commit_pick` alle Karten `present({ "selected": index == i })` aufrufen.
- **Controller**: `focus_neighbor_*` in Roster-Grid setzen.

Ausführliche Matrix: `docs/interactive_states.md`.
