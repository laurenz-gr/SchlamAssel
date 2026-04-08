# Aktueller Screen-Audit (Code-Stand)

**Aktualisiert:** Nach UI-Pass (Meta-Teaser, Pre-Race-Kurztext, Shop-Selection, Result ohne Mini-Scroll) — ältere Tabellenzeilen unten als „vorher“ lesbar; siehe Abschnitt **Aktueller Überblick**.

Stand: Analyse der Szenen unter `godot/ui/screens/` und zentraler Komponenten (`header_bar`, `PanelCard`-Variationen, `OddsCalculator`).

## Aktueller Überblick (kurz)

| Screen | Wesentliche Änderung |
|--------|----------------------|
| Title | `MetaStrip` = `localized_main_menu_teaser()`; Tooltip mit voller Summary + Unlocks; Spacer vor Buttons. |
| Hauptmenü | `show_run_stats: false`; Meta wie Title; Spacer. |
| Pre-Race | Kurztext + Tooltip; kompakte Quotenzeile; Details ohne Scroll-Pflicht im Kernfluss. |
| Shop | `UiCardSelectable`, Kauf nur per Primär-CTA, `action_footer`. |
| Ergebnis | `action_footer`; Rich-Text-Sektionen `fit_content`, kein `scroll_active` in Summary/Why. |

## Methodik

- Szenenstruktur (`.tscn`) und Datenfluss (`.gd`) geprüft.
- Theme: `main_theme.tres` / `game_ui_theme.tres` — wiederkehrende `StyleBoxFlat`-Panels mit abgerundeten Ecken (nicht pixel-snapped).
- Textquellen: u. a. `OddsCalculator.pre_race_details_bb`, `explain_odds`, Header-Zeilen.

---

## Title Screen (`title_screen.tscn`)

| Problem | Beobachtung |
|--------|-------------|
| Leere Mitte | Zentrierte Titelzeilen + MetaStrip + Button-Leiste; kein visuelles Heldenelement (Logo/Illustration) in der Szene. |
| Meta-Info | `MetaStrip` nutzt jetzt **eine** Teaser-Zeile (`localized_main_menu_teaser`) + Tooltip — weniger Statistik-Dump. |
| Fokus | Primäraktion vorhanden, aber kompositorisch nah an „Formular mit drei Buttons“. |

---

## Hauptmenü (`main_menu_screen.tscn`)

| Problem | Beobachtung |
|--------|-------------|
| Leere Fläche | `VBox`: HeaderBar → MetaStrip → drei Buttons; großer vertikaler Raum ohne Charakter. |
| Statistik auf einen Blick | **Gemildert:** Teaser-Zeile sichtbar, volle Summary/History im Tooltip (`localized_main_menu_teaser` + `UI_TITLE_META_STRIP_TOOLTIP`). |
| Header = Box | **Gemildert:** `show_run_stats: false` — kein Budget/Rennen auf der Menü-Startseite. |
| Kein Hero | Kein Assel-/Terrarium-/Stall-Motiv; nur Backdrop + UI. |

---

## Pre-Race (`pre_race_screen.tscn` + `pre_race_screen.gd`)

| Problem | Beobachtung |
|--------|-------------|
| Drei-Spalten-Info | Links: Track + Roster + Label; Mitte: Details + Traits; Rechts: Odds + Bet — viele gleichwertige Panels. |
| Textwand | **Gemildert:** Kurzform + Tooltip für Volltext; kein Scroll-Pflicht im Standard-Fluss für `DetailsLabel` (`pre_race_details_short_bb`, `bbcode_to_plain`). |
| Doppelte Logik | Trait-Infos zusätzlich im Trait-Chip + im BBCode-Block; `explain_odds` landet in `OddsPanel`-Titel (`UI_ODDS_PREVIEW_FULL`) — mehrfach ähnliche Aussagen (Fit, Training, Varianz). |
| Roster-Scroll | `PreRaceRosterPanel` nutzt `ScrollContainer` — bei 6 Asseln ok, wirkt aber wie generische Liste-UI. |
| Fokus | Keine klare „Hero“-Karte für die gewählte Assel; Auswahl läuft über `set_highlight_only` im Roster. |

---

## Shop (`shop_screen.tscn` + `shop_screen.gd`)

| Problem | Beobachtung |
|--------|-------------|
| Drei gleiche Kästen | **Gemildert:** `UiCardSelectable`, strukturierte Karten, Badge/Icon über `ShopOfferPresentation` / Daten. |
| Keine Selektion | **Behoben:** Sichtbarer Selected-State; Klick wählt, Kauf nur über Primär-CTA. |
| CTA | `action_footer` / `FooterBar`; `primary_disabled` wenn keine Angebote. |
| Inhalt | Strukturierte Felder (Titel, Tagline, Chip) statt eines einzigen `\n`-Blocks. |

---

## Ergebnis (`result_screen.tscn`)

| Problem | Beobachtung |
|--------|-------------|
| Scroll-Pflicht | **Behoben (Mini-Scroll):** `fit_content = true`, `scroll_active = false`, keine fixen Mindesthöhen in den Rich-Text-Feldern. |
| Panel-Stapel | HeaderBar + FinishSummaryCard + Outcome + zwei Sektionen — viele Boxen/Blöcke. |

---

## Meta (`meta_screen`)

| Problem | Beobachtung |
|--------|-------------|
| Scroll | `ScrollContainer` für Unlock-Zeilen — für lange Listen sinnvoll, aber verstärkt „Tool“-Feeling. |

---

## Gemeinsame Querschnittsprobleme

1. **Typografie**: Theme-Default + `theme_override_font_sizes` (z. B. Title 42px) — **keine** eingebettete Pixel-UI-Font in den geprüften Themes; `UiTypography` definiert nur Konstanten, kein Font-Resource-Mapping.
2. **PanelCard-Übernutzung**: `HeaderBar`, `TrackPreviewPanel`, `PreRaceRosterPanel`, `OddsPanel`, Karten — identisch dunkle Rechtecke mit Rand.
3. **Sichtbare Stats**: Budget und Rennindex in fast jedem Screen über `HeaderBar.present`; Quoten/Probs zusätzlich in `OddsPanel`-Titel.
4. **Auswahlzustände**: Buttons haben Theme-Zustände; Karten/Listen oft ohne klares selected/focus.

---

## Checkliste „Explizit prüfen“ (Antwort)

| Frage | Kurzantwort |
|-------|-------------|
| Hauptmenü einladend oder Formular? | Tendenz **Formular/Status-Header** (MetaStrip + Budget/Rennen). |
| Schrift zu Sprite-Passung? | **Nein** — System-Default-Sans, nicht Pixel-UI. |
| Zu viele Boxen? | **Ja** — viele `PanelCard`-Instanzen. |
| Zu viele Stats? | **Ja** — Header + Odds + Details-Block. |
| Zu viel Lesen vor Handeln? | Pre-Race **ja**; Shop mittel. |
| Shop: Auswahl klar? | **Nein** — kein visuelles Selected. |
| Wichtige Texte ohne Scroll? | Pre-Race/Result **oft nein** (Details/Why). |
| Texte in Container? | Risiko bei langen DE-Strings in einzeiligen Shop-Karten. |
| Klarer Fokus pro Screen? | **Schwach** — konkurrierende Spalten. |
| Spiel oder App-Prototyp? | **Tendenz Prototyp** — funktional, wenig Inszenierung. |

Siehe auch: `docs/ui_visual_rework.md`, `docs/box_reduction_strategy.md`, `docs/stat_visibility_rules.md`.
