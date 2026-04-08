# Pixel UI — Text Rewrite Plan

Ziel: **1-Liner** und **Chips** statt Absätze auf Kernscreens.

## Stand (teilweise umgesetzt)

- Pre-Race: `*_SHORT` + Tooltip für Volltext; kompakte Quotenzeile (`UI_ODDS_PREVIEW_COMPACT`).
- Ergebnis: keine scrollenden Mini-Panels in `SummaryText`/`WhyText` mehr (`fit_content`); Inhalt kann bei Bedarf weiter strukturiert werden.
- Header/Meta: Hauptmenü + Title mit Teaser-Zeile und Tooltip statt Statistik-Dump.

## Pre-Race

| Alt | Neu |
|-----|-----|
| Ein Key `UI_PRE_RACE_DETAILS_QUAL` mit allem | `*_SHORT` + `*_DETAIL_TOOLTIP` oder Trait einzeln |
| `ODDS_EXPLAIN_QUAL_LINE` im Panel-Titel | Chips: Strecke / Form / Risiko |

## Shop

| Alt | Neu |
|-----|-----|
| Name+Description+Kategorie in einem Label | Titelzeile + 1-Liner + Badge + Tooltip Volltext |

## Result

| Alt | Neu |
|-----|-----|
| Zwei scrollende RichText-Blöcke | Eine Kurz-Zusammenfassung + optional „Mehr“ |

## Header / Meta

| Alt | Neu |
|-----|-----|
| Budget + Rennen überall prominent | Run-Screens: kompakt; Menü: weglassen oder 1 Chip |

## Lokalisierung

- DE: kurze `msgstr`; keine doppelten Sätze.
- Gettext `\n` ein Backslash (Projektregel).
