# Tooltip System

## Architektur
- `res://ui/tooltip_manager.gd`: zentrale API + Priorität + Positionierung.
- `res://ui/components/tooltip_panel.tscn`: visuelle Darstellung.

## API
- `show_simple(title_key, body_key, anchor_pos, priority=0)`
- `show_rich(payload)` mit optional `lines[]`, `mode`, `priority`
- `hide_local(priority_threshold=9999)`

## Prioritätslogik
- Ein aktiver Tooltip mit höherer Priorität blockiert niedrigere Prioritäten.
- Neue Tooltip-Anfragen mit höherer Priorität ersetzen den aktuellen Tooltip.

## Positionierung
- Standard: Maus/Anker + Offset `(+14,+14)`.
- Clamping am Viewport-Rand.
- Fallback-Größe bei erstem Render.

## Schließlogik
- Lokal pro UI-Interaktion (`hide_local`).
- Vorbereitet für spätere `queue_close()`-Strategie.

## Input-Erweiterbarkeit
- Maus: sofort nutzbar.
- Controller/Touch: via Übergabe expliziter `anchor_pos` schon vorbereitet.
