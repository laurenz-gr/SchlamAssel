# Scroll & Overflow Rules

## Regeln

1. **Kein Scroll** für Standard-Kurztexte (&lt; 8 Zeilen bei Body-Font).
2. **ScrollContainer** nur bei: Meta-Unlock-Liste, lange Historie, **bewusst** optionalen Lore-Panels.
3. **Pre-Race, Shop, Ergebnis**: primärer Pfad **ohne** Scroll bis mindestens 1280×720 und 1600×900.

## Stand (Code, nach UI-Pass)

| Stelle | Befund |
|--------|--------|
| `pre_race_screen.tscn` → `DetailsLabel` | Kurztext + Volltext per Tooltip; `fit_content` / kein Scroll-Pflicht im Standard-Fluss (siehe `pre_race_screen.gd`, `OddsCalculator.pre_race_details_short_bb`). |
| `result_screen.tscn` | `SummaryText`, `WhyText`: `fit_content = true`, `scroll_active = false`; fixe Mindesthöhen entfernt. |
| `meta_screen` | `ScrollContainer` für Unlocks — **ok**, aber Höhe max. nutzen statt Mini-Scroll. |

## Frühere Ist-Probleme (Archiv)

| Stelle | Befund (historisch) |
|--------|--------|
| `pre_race_screen.tscn` → `DetailsLabel` | `scroll_active = true`, Mindesthöhe — lädt zu Scroll ein. |
| `result_screen.tscn` | `SummaryText`, `WhyText` mit Scroll und fixen Mindesthöhen. |

## Maßnahmen

- Text **kürzen** (Keys splitten) vor Layout-Tuning.
- `RichTextLabel`: `fit_content = true` wo möglich; Container wächst, bis `max_height` — dann erst Scroll.
- `scroll_active = false` als Default für neue Screens; nur aktivieren nach Content-Audit.

## Breakpoints

- Mindestauflösung laut Projekt: **1280×720** — alle Pflicht-CTAs und Kerninfos ohne Scroll sichtbar.
- Kleinere Auflösungen: `UiScaleRoot` skalieren, nicht Scroll erzwingen.
