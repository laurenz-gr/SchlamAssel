# Pixel UI — Asset Needs

## Fonts (Pflicht)

| Asset | Zweck |
|-------|--------|
| `assets/fonts/ui_pixel_main.ttf` oder `.fnt` | Font A — UI-Identität |
| Optional `assets/fonts/ui_reading.ttf` | Font B — längere Texte |

**Lizenz**: OFL oder projektkompatibel; im README kurz nennen.

## Ninepatch / Sprites (High impact)

| ID | Verwendung |
|----|--------------|
| `ui_frame_primary_9patch` | Primärpanel — Holz/Kork-Rand |
| `ui_frame_card_9patch` | Selectable Cards |
| `ui_chip_bg` | Badges |
| `ui_selection_ring` | Shop/Roster selected |
| `ui_banner_ragged` | optionale untere Kante Banner |
| `ui_modal_dim` | nur wenn vom Flat abweichen |

Bis Import: **Flat-Styles** in `main_theme.tres` nutzen (semantisch getrennt).

## Icons

- Rarity-Diamanten klein (16px).
- Kategorie-Icons Relikt vs. Upgrade.

---

## Priorisierung

- **High / Low**: Font A importieren + `font_roles` zuweisen.
- **High / Medium**: Primary/Card Ninepatch-Set.
- **High / High**: vollständiges Terrarium-UI-Pack (alle Panels).
