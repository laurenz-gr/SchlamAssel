# Selection State Spec

## Zustände (Pflicht-Matrix)

| Zustand | Visuell mindestens | Audio (optional) |
|---------|-------------------|------------------|
| normal | Basis-Style | — |
| hover | Rand oder Helligkeit **≠** normal | hover-SFX |
| pressed | dunkler / inset 1px | click |
| **selected** | **Gold-/Moss-Rand 2px** + ggf. Inset-Licht | select |
| focused | **eigener** Fokus-Ring (nicht = hover) | — |
| disabled | Opacity ≤ 0.45 + kein Hover | — |
| recommended | kleines Badge „!“ / grüner Punkt | — |
| rare / special | Rarity-Farbe / Icon-Ecke | — |

## Selected — Pflicht

Mindestens **zwei** von: Rahmen, Farbwechsel, Inset, Marker/Badge, Sprite-Scale +1px, kurzer Pulse (VFX).

**Verboten**: Auswahl nur durch 5 %-Helligkeit oder nur Textfett.

## Komponenten

- **Assel-Roster**: `CardSelectable` / Zellen mit `theme_type_variation` Wechsel.
- **Shop**: drei Karten; genau eine `Selected` sichtbar; erste Karte default-selected beim Öffnen **oder** CTA disabled bis Wahl.
- **Tabs**: aktive Tab-Fläche + Unterstrich.
- **Buttons**: Theme hat bereits pressed/disabled — Fokus für Gamepad separat.

## Godot

- `UiCardSelectable` (`card_selectable.gd`) setzt `theme_type_variation` nach State.
- `focus`/`focus_neighbor_*` für Controller im Roster/Shop setzen.
