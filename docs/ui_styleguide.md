# UI Styleguide - SchlamAssel

## Designprinzip
- Klarheit vor Deko.
- Interaktive Elemente sind sofort als interaktiv erkennbar.
- Visuelle Hierarchie folgt Spielentscheidung, nicht Ornament.

## Typografie
Referenzwerte (Theme):
- `text_xs`: 13 (sekundaere Labels)
- `text_sm`: 15 (Hilfstext)
- `text_md`: 16 (Standard)
- `text_lg`: 20 (Section Title)
- `text_xl`: 24 (Screen Title)

Regeln:
- Fliesstext minimum 15.
- Keine langen RichText-Bloecke ohne Zwischenueberschriften.
- Ziffern in Budget/Quoten moeglichst tabellarisch ausrichten.

## Spacing
- Basiseinheit: 4 px.
- Empfohlene Schritte: 8, 12, 16, 24, 32.
- Card-Innenabstand: 12-16.
- Abstand zwischen primaeren Layoutgruppen: 16-24.

## Farbrollen
Aus dem bestehenden Theme weitergefuehrt:
- `color_bg_panel`: dunkles Terrarium-Blaugruen
- `color_text_primary`: helles Off-White
- `color_text_secondary`: abgeschwaechtes Grau
- `color_action_primary`: moosgruen
- `color_action_secondary`: neutral dunkel
- `color_warning`: gelb/ocker
- `color_danger`: rotbraun
- `color_success`: sattes gruen
- `color_info`: blauviolett

## Rarity-Farben (nur Akzent, nie alleiniger Trager von Bedeutung)
- Common: neutral grau
- Uncommon: gruen
- Rare: blau
- Epic: violett
- Legendary: amber/gold

Zusaetzlich immer Icon/Label, damit Farbe nicht allein entscheidend ist.

## Komponenten
## Panels
Varianten:
- `panel/default`
- `panel/raised`
- `panel/warning`
- `panel/tooltip`

## Buttons
Typen:
- Primary (fortfahren, bestaetigen)
- Secondary (zurueck, optional)
- Destructive (abbrechen/reset)
- Ghost (non-critical inline action)

Zustaende:
- `normal`
- `hover`
- `pressed`
- `focus`
- `selected` (toggle/switch cards)
- `disabled`

## Cards
Card-Typen:
- Assel-Card
- Wett-Card
- Upgrade-Card
- Unlock-Card

Pflichtbereiche je Card:
- Titel
- Effekt in 1-2 Zeilen
- Kontext-Badge (Risk, Rarity, Synergie)
- Aktion

## Tooltip-Stile
- `tooltip/basic`: 1-2 Zeilen
- `tooltip/extended`: mehrere Abschnitte (Effekt, Trigger, Synergie)
- `tooltip/system`: Mechanikerklaerung mit Beispiel

## Fokus/Hover/Selected Konsistenz
- Hover: deutlicher Rand + leichter Hintergrundlift
- Selected: persistente Outline + Iconmarker
- Focus (Controller/Keyboard): starke, kontrastreiche Focus-Ring-Variante
- Disabled: niedriger Kontrast, aber weiterhin lesbar

## Aktionssprache
- Primaere Aktion: eindeutiges Verb (`Wette platzieren`, `Weiter`, `Freischalten`)
- Sekundaer: neutral (`Zurueck`, `Details`)
- Destruktiv: explizit (`Zuruecksetzen`, `Verwerfen`)

## Risiko-Kommunikation
Fuer `Warning / Risk / High Odds` immer drei Ebenen:
1. Icon/Bage sichtbar
2. Kurzlabel direkt (`Hohes Risiko`)
3. Tooltip mit Ursache und Konsequenz
