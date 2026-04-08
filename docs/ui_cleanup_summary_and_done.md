# UI Cleanup — Abschluss, Priorität, „Done“

## 1. Größte UI-Sünden (aktueller Build)

1. **PanelCard-Monokultur**: Fast jede Info sitzt im gleichen dunklen Rechteck (`PanelCard`) — wirkt wie Admin-UI, nicht wie Spiel.
2. **Typografie**: Keine durchgängige Pixel-UI-Schrift; Theme-Defaults wirken generisch neben Pixel-Sprites.
3. **Hauptmenü**: Leere Mitte + sichtbare Meta-Zweizeiler + Header mit Budget/Rennen — **Formular-Charakter**, wenig Einladung.
4. **Pre-Race-Textwand**: `pre_race_details_bb` + `explain_odds` im Odds-Titel — Redundanz und Scroll in `DetailsLabel`.
5. **Shop ohne Selektions-UI**: Drei gleiche Karten, kein visuelles `selected`, CTA immer aktiv — kein klares „ich habe X gewählt“.
6. **Statistik-Überfluss**: Budget/Rennen/Quoten/Chance gleichzeitig im Blick — zu viel „System“.

---

## 2. Kleinste starke Überarbeitung (Maximum Wirkung / Minimum Scope)

1. **Global**: Eine **Pixel-UI-Font** als Theme-`default_font` + Button/Label-Overrides.
2. **Hauptmenü**: Hero-Zeile (Titel + optional Sprite), Meta auf **eine** Zeile oder Tooltip; Header **minimal** (nur Titel) oder Budget weglassen.
3. **Pre-Race**: `DetailsLabel` auf **Kurztext** + Tooltip/„Mehr“; Odds-Zahlen getrennt von Explain; **eine** Karte für gewählte Assel visuell vergrößern.
4. **Shop**: `PanelCardSelected` + Hover; erste Karte beim Öffnen klar selected; optional CTA disabled bis Klick.
5. **Boxen**: HeaderBar nicht als volles Panel; Odds als Streifen statt Kasten.

---

## 3. Empfohlener kompletter Cleanup-Plan (Phasen)

| Phase | Inhalt |
|-------|--------|
| **A** | Fonts + Theme-Typo-Hierarchie + Fokus-Ring ≠ Hover |
| **B** | Main Menu Komposition + Meta-Reduktion |
| **C** | Pre-Race: Layout 2-Spalten, Text-Keys splitten, Scroll default aus |
| **D** | Shop: Karten-Visuals, Rarity, Icons, Selection-State, Footer-Logik |
| **E** | Ergebnis: ein Screen ohne Pflicht-Scroll |
| **F** | SFX/VFX leise einfädeln, Manifeste abarbeiten |

---

## 4. Priorisierung (Impact / Aufwand)

| Maßnahme | Bucket | Impact / Aufwand |
|----------|--------|-------------------|
| Pixel-Font + Theme | Must-have sofort | **High / Low** |
| Main Menu Hero + Meta kurz | Must-have sofort | **High / Medium** |
| Shop selected/hover Styles | Must-have sofort | **High / Low** |
| Pre-Race Text split + Layout | Sehr sinnvoll danach | **High / Medium** |
| Ninepatch-Panels statt Flat | Sehr sinnvoll danach | **High / High** |
| Ergebnis ohne Scroll | Danach | **Medium / Medium** |
| Menü-Partikel, elaborate VFX | Später / Polish | **Low / High** |

---

## 5. Font / Asset / Text / SFX — Liste (Kurz)

- **Font**: 1× primäre UI-Pixelfont-Datei + Theme-Wiring.
- **Assets**: Selection-Rahmen, Rarity-Badges, optionales Hero-Frame (`docs/ui_cleanup_asset_needs.md`).
- **Text**: neue Keys für Kurzformen und Chips (`docs/ui_cleanup_localization_needs.md`).
- **SFX**: Hover/Select/Confirm Shop + Menü (`docs/ui_cleanup_sfx_needs.md`).
- **VFX**: dezente Selection-Pulse (`docs/ui_cleanup_vfx_needs.md`).

---

## 6. Definition of Done („Done when“)

Das UI-Cleanup gilt als **done**, wenn:

- **Hauptmenü**, **Pre-Race** und **Shop** subjektiv nicht mehr „leer/generisch“ wirken (Review mit 2 Personen oder Checkliste in `docs/current_screen_problems.md`).
- **Typografie** konsistent pixelart-nah und lesbar (DE/EN).
- **Textmengen** im Kernfluss reduziert; keine Pflicht-**Scroll**-Flächen für Standardtexte auf 1280×720.
- **Auswahl** im Shop und Pre-Race **auf einen Blick** erkennbar.
- **Slop-Boxen** messbar reduziert: Header/Odds nicht mehr drei gleiche Full-Panels ohne Grund.
- **Stats** nicht mehr gleichzeitig überladen (kein Budget + Rennen + lange Erklärung + alle Traits ohne Struktur).

Optional messbar: keine überlappenden Controls bei 1280×720 und DE-Strings in den drei Kern-Screens.

---

## 7. Stand nach Umsetzung (2026-04, Auszug)

Erledigt oder deutlich verbessert im Code:

- **Hauptmenü**: Meta-Teaser eine Zeile, volle Infos im Tooltip; Header ohne Run-Stats auf der Startseite; Spacer vor Buttons.
- **Title**: gleiche Teaser-Zeile wie Hauptmenü + Tooltip mit Summary/Unlocks; Spacer vor Buttons (`title_screen.gd` / `.tscn`).
- **Pre-Race**: Kurzdetails + Tooltip; kompakte Quotenzeile; weniger Scroll-Pflicht (`pre_race_screen`, `odds_calculator`).
- **Shop**: `UiCardSelectable`, Auswahl vs. Kauf getrennt, `action_footer`, Angebots-Präsentation mit Icon/Badge.
- **Ergebnis**: `action_footer`; `SummaryText`/`WhyText` ohne inneres Scroll (`fit_content`).

Weiterhin offen / Polish: Hero-Illustrationen, Ninepatch-Vollmigration, optionale VFX/SFX aus Manifesten, ggf. äußerer Scroll nur bei extrem kleinen Viewports.
