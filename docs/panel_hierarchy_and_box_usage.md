# Panel Hierarchy & Box Usage

## Prinzip

**Eine** primäre Fläche pro Screen (Hero oder Hauptkarte), alles andere **Chips, Text oder dünne Streifen** — nicht n gleiche `PanelCard`-Quadrate.

## Hierarchie-Ebenen

1. **Ebene A — Held**: größte nicht-interaktive oder semi-interaktive Fläche (Illustration, große Assel-Karte).
2. **Ebene B — Entscheidung**: interaktive Karten/Buttons (Shop, Roster).
3. **Ebene C — Kontext**: Odds, Budget — kleiner, weniger Rahmen.
4. **Ebene D — Navigation**: Footer, zurück.

## Wann welcher Container

| Inhalt | Container |
|--------|-----------|
| Screen-Titel + 2 Meta-Zahlen | **Kein** Panel — `HBox` mit Titel + Chips |
| Track-Kurzinfo | Ein **halbhoher** Streifen oder kompakte Karte |
| Liste 6 Asseln | Grid in **einem** Panel **oder** freischwebende Zellen mit gemeinsamem Hintergrund |
| Shop 3 Optionen | Drei Karten **mit** unterschiedlicher Silhouette/Rarity — nicht drei gleiche |
| Erklärungstext &gt; 5 Zeilen | Tooltip / Accordion — **kein** Standard-Scroll im Hauptfluss |

## Zusammenlegen

- **HeaderBar + MetaStrip im Main Menu**: zu **einer** Fuß-/Kopf-Lösie ohne doppelte Panel-Lesung.
- **Pre-Race**: `OddsPanel` + `DetailsLabel` nicht beide volle Panels — Odds als Zahl + Chips, Details als Teil der Hero-Karte.

## Template-Optik vermeiden

- Abwechslung: mal `PanelContainer`, mal nur **ColorRect** 1px Linie, mal reines Label mit Schatten.
- Einheitliche **Innenabstände** (`spacing.gd`) wichtiger als einheitliche **Rahmen**.
