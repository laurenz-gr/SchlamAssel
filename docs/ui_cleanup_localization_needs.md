# UI Cleanup — Localization Needs

> Ergänzt `data/ui_text_manifest.json` und `.po`-Workflow.

## Manifest (`data/ui_text_manifest.json`)

- **`text_keys`**: Vereinigung aus allen `msgid`-Einträgen `UI_*` in `godot/localization/en.po` (aktuell **243**) plus reservierte Keys, die noch **nicht** in der `.po` stehen (z. B. geplante Kurztexte).
- **`text_keys_pending_po`**: Sollte **leer** sein, sobald alle geplanten Keys in `en.po`/`de.po` stehen; andernfalls in Gettext nachziehen. Manifest-Version wird bei Vollsync erhöht (aktuell v4 = nur Keys aus `en.po`).
- **`source_po`**: Referenzdatei für den Abgleich (`version` bei größeren Manifest-Änderungen erhöhen).

**Automatischer Abgleich:** `python3 scripts/check_ui_text_manifest.py` (oder `npm run check:ui-manifest`) — prüft, dass `text_keys` und `text_keys_pending_po` zu `en.po` passen; Exitcode 1 bei Abweichung.

## Neue / zu splittende Keys (Auswahl)

| Key-Zweck | Hinweis |
|-----------|---------|
| `UI_MAIN_MENU_META_ONE_LINE` | Kurz-Teaser statt zwei Zeilen |
| `UI_PRE_RACE_HERO_LINE` | Eine Zeile: Name + Kurz-Fit |
| `UI_PRE_RACE_DETAILS_MORE` | Button „Details“ / „Mehr“ |
| `UI_ODDS_LINE_SHORT` | Quoten ohne eingebetteten Explain-Paragraph |
| `UI_SHOP_HOOK_*` | Vergleichs-Hooks (pro Kategorie oder dynamisch) |
| `UI_SHOP_CARD_CATEGORY_BADGE` | Kurz: Relikt / Upgrade |
| `UI_RESULT_SUMMARY_ONE_SCREEN` | Gekürzte Summary ohne Scroll-Pflicht |

## Bestehende Keys anpassen

- `UI_PRE_RACE_DETAILS_QUAL` — kürzen oder in `*_SHORT` + `*_EXTENDED` splitten.
- `ODDS_EXPLAIN_QUAL_LINE` — nicht als einzige Zeile im Panel-Titel; Teilstrings für Chips.

## Gettext-Regeln (Projekt)

- `\n` in `msgstr` nur ein Backslash (siehe AGENTS.md).
- DE: keine doppelten Info-Sätze (gleiche Aussage in zwei Bullet-Listen).

## Reihenfolge

1. Kurztexte englisch finalisieren → DE übersetzen.
2. In Godot `Localization` testen: längste DE-Strings in Shop/Header.
