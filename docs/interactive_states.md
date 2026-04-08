# Interactive States (vollständige Matrix)

Jeder Zustand muss **ohne Farbe allein** erkennbar sein (Form + Helligkeit + optional Icon).

## Zustände (Definition)

| Zustand | Visuell | Audio (optional) |
|---------|---------|------------------|
| normal | Basis-StyleBox | — |
| hover | hellerer Rand / leichte Erhebung | `sfx_ui_hover_soft` |
| pressed | dunkler Fill, 1px „drücken“ | `sfx_ui_click` |
| selected | **starker** Rand (Gold), ggf. innere Füllung | `sfx_ui_select_confirm` |
| disabled | reduzierte Opacity **und** kein Hover | — |
| focused (Tastatur) | **eigener** Focus-Ring (nicht identisch mit Hover) | — |
| recommended | kleines Badge „Empfohlen“ oder grüner Punkt | — |
| rare / special | Rarity-Farbe am Badge oder Kartenecke | — |
| confirmed (kurz) | Check-Flash 150ms nach Kauf | `sfx_ui_shop_pick` |

## Komponenten

### Shop-Karten (`UiRelicCard`, `UiRewardCard`)

- States: normal → hover → pressed → **selected** (persistent bis andere Karte).
- Implementierung: `theme_type_variation` wechseln oder Child-`NinePatchRect` „frame“ sichtbar schalten.

### Assel-Auswahl (`PreRaceRosterPanel`)

- Selected: andere Hintergrundfarbe als Hover (Hover = Vorschau, Selected = Commit).
- Fokus: bei Controller-Navigation Rahmen um fokussierte Zelle.

### Buttons

- Bereits im Theme; sicherstellen: **disabled** nicht per `modulate` auf Parent (kann Kinder mitziehen).

### Tabs (falls genutzt)

- Aktiver Tab: Füllung + untere Linie; inaktiv: nur Text.

### Menüpunkte

- Wie sekundäre Buttons; selected nicht nötig außer bei aktiver Route (dann dezenter Marker).

## Nicht erlaubt

- Selected nur durch leichte 5 %-Helligkeit — zu schwach.
- Focus == Hover (Tastatur-Nutzer verlieren Orientierung).
