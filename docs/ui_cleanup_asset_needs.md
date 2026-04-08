# UI Cleanup — Asset Needs

> Ergänzt `data/ui_asset_manifest.json` (Wave `ui_visual_cleanup_2026`).

## Must-have

| Asset-ID | Verwendung | Notiz |
|----------|------------|-------|
| `ui_hero_main_menu_frame` | Hauptmenü: Rahmen um Illustration/Hero | Ninepatch |
| `ui_menu_assel_silhouette` oder animiertes Sprite | Charm, nicht leere Mitte | optional Loop |
| `ui_selection_frame_shop` | Shop selected state | 9-Slice Gold |
| `ui_selection_frame_roster` | Pre-Race Assel-Grid | dünn, pixel-scharf |
| `ui_badge_rarity_common` / `rare` / `risk` | Shop-Karten | 16–24px hoch |
| `ui_chip_meta_budget` | Kompakte Budget-Anzeige | Icon + Platz für Zahl |
| `ui_odds_strip_bg` | Quoten ohne Voll-Panel | horizontal |

## Should-have

- `ui_card_backplate_variants` ×3 (common / rare / special) für Shop.
- `ui_icon_trait_placeholder` wenn Trait kein Bild hat.

## Später / Polish

- Partikel „Staub“ beim Menü-Wechsel.
- Stempel-Graphic für Ergebnis (Win/Loss) größer und lesbarer.

## Produktion

- Pipeline siehe `docs/superpowers/specs/ui-pixel-art-and-production.md` (Aseprite, Export PNG).
