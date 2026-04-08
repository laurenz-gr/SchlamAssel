# UI Layout Guide - SchlamAssel

## Layout-Grundregeln
- Container-first: `MarginContainer`, `VBoxContainer`, `HBoxContainer`, `GridContainer`.
- Keine harte Pixelpositionierung fuer produktive Layouts (nur fuer kleine Effekte).
- Einheitliche Innenabstaende: 8 / 12 / 16 / 24 px (bei Referenz-Scale).
- Inhalt zuerst vertikal strukturieren, dann horizontal aufteilen.

## Screen-Raster
Referenz: 16:9, basisorientiert auf 1280x720.

- Safe Area: 24 px aussen
- Hauptbereich: Header (10-12%), Content (70-76%), Footer/CTA (12-18%)
- Max. Textbreite fuer Fliesstext: 70-80 Zeichen

## Panel-Template
Jedes grosse Panel folgt diesem Aufbau:
1. Header: Titel + kurze Kontextzeile
2. Primary Info Block: die wichtigste Entscheidung des Screens
3. Secondary Info Block: erklaerende Details
4. Actions Footer: Primary CTA links/rechts konsistent, Secondary CTA klar separiert

## Informationsarchitektur pro Phase
## Pre-Race
Direkt sichtbar:
- Strecke (Name, Typ, Hauptbedingung)
- Wetter/Feuchtigkeit/Hitze (einzeilige Werte + visuelle Marker)
- Teilnehmerliste mit Auswahlzustand
- Basis-Quoten (Win/Place)
- Budget + geplanter Einsatz

On demand (Tooltip/Details):
- Trait-Details pro Assel
- Track-Regelerklaerung im Detail
- Quotenherleitung (Fit/Traits/Training/Varianz)

Layout:
- Links: Teilnehmer + Auswahl
- Mitte: Streckenkarte/Conditions
- Rechts: Quick-Bet-Preview + Budget
- Footer: `Weiter zu Wetten`

## Race
Direkt sichtbar:
- Platzierung Top 3 + Spieler-Assel
- 2-4 wichtigste aktive Trigger/Events
- Kurzstatus (Tempo, Momentum, Debuff/Bonus)

Nicht direkt sichtbar:
- volle Event-Historie
- tiefe numerische Sim-Werte

Layout:
- Oben: kompakte HUD-Leiste
- Rechts: Event-Ticker (max. 3 gleichzeitige Zeilen)
- Unten: Kontext-Info/Controls

## Result
Direkt sichtbar:
- Sieg/Niederlage
- Auszahlung (brutto/netto)
- Nächster Schritt

Erklaerungsebene:
- "Was ist passiert?" (Event-Liste)
- "Warum?" (Faktoren gewichtet)
- Belohnungen/Unlocks

Layout:
- Header: Outcome + Budgetdelta
- Mitte links: Placements + Bets
- Mitte rechts: Why-Panel
- Footer: Continue CTA, optional "Details anzeigen"

## Shop / Upgrade
Direkt sichtbar:
- 3-5 Angebote in vergleichbarer Card-Struktur
- Seltenheit, Effekt, Build-Relevanz
- Sofortwirkung und Synergiehinweis

On demand:
- genaue Formelwerte
- langfristige Meta-Wirkung

Layout:
- Grid oder vertikale Kartenliste (abh. von Bildschirmbreite)
- immer eine Vergleichszeile "Aktuelle Build-Schwerpunkte"

## Meta / Unlocks
Direkt sichtbar:
- Fortschritt (Leiste + Meilensteine)
- neue Freischaltungen
- aktive Ziele

On demand:
- Run-Historie
- tiefe Statistik

Layout:
- Tabs: `Freischalten`, `Codex`, `Statistik`, `Ziele`

## Responsive-Regeln
- Unter 1280 Breite: 3-Spalten auf 1-2 Spalten umbrechen.
- Unter 960 Breite: Secondary Panels in Accordion/Tab verlagern.
- Tooltip nie groesser als 40% der Breite und 55% der Hoehe.

## Progressive Disclosure Regeln
Direkt sichtbar bleiben immer:
- aktuelle Entscheidung
- aktuelles Risiko
- unmittelbare Konsequenz

Nur auf Nachfrage:
- tiefe Mechanik
- komplette Log-Historie
- Randparameter

## Kritische Stellen fuer Ueberladung (zu vermeiden)
- Result-Screen als unstrukturierter Textblock
- Race-HUD mit gleichzeitig Quoten, Traits, Relikten, Eventlog, Stats
- Shop-Card ohne Vergleichsanker (fuehrt zu "unentscheidbar")
