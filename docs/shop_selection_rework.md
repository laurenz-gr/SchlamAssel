# Shop Selection Rework

## Umsetzung (Stand Code)

- Karten erben `UiCardSelectable` — sichtbarer Selected-State; Klick auf Karte **nur Auswahl**, Kauf über Primär-CTA (`action_footer.tscn` / `FooterBar`).
- `primary_disabled`, wenn keine Angebote; `ShopOfferPresentation` für Icon, Badge, Akzentfarbe; `UpgradeData.shop_icon` optional.
- `relic_card` / `reward_card`: strukturiertes Layout (Titel, Tagline, Chip).

## Ist (historisch / teils überholt)

- `shop_screen.tscn`: Header + `ShopHint` + drei Karten + Footer.
- Früher: ein Block-Label mit `\n`, keine visuelle Selektion, CTA immer aktiv — durch Umsetzung oben adressiert.

## Soll

### Pflicht

1. **Selected State**: genau eine Karte mit `PanelCardSelected` (Goldrand, leichte Helligkeit).
2. **Hover**: von normal unterscheidbar (Rand oder Y-Nudge).
3. **Rarity / Kategorie**: Badge oben links (Relikt / Upgrade / Selten).
4. **Icon**: Relikt-Sprite oder Platzhalter-Icon aus `GameAssetPaths` / Daten-Resource.
5. **1-Liner**: Hook wie „Gut für Außenseiterwetten“ — eigener Key oder generiert aus Tags.
6. **CTA**: `primary_disabled = true` bis erste Auswahl getroffen (optional, wenn UX-Team einverstanden — aktuell ist Slot 0 implizit gewählt durch `_selected_offer_index = 0`; dann stattdessen **explizit** erste Karte visuell selected bei `present_from_state`).

### Karten-Differenzierung

- **Hintergrund**: drei Varianten (common / rare / risk) als StyleBox oder Subtexture.
- **Vergleich**: eine Zeile „vs. andere Optionen“ nur bei Bedarf (Tooltip).

### Layout

- Gleiche Mindesthöhe, **einheitliche** Textbereiche (Titel oben, Body Mitte, Meta unten).
- Lange DE-Texte: `autowrap` + Mindestbreite 200px.

### Signale

- Beibehalten: `selected` / `claimed` — erweitern um `hover`-Feedback via `_mouse_enter`/`exit` oder Button-intern.

## Content-Beispiele (Qualität statt Zahlen)

- „Stärkt frühe Rennphase“
- „Sicherer Allround-Bonus“
- „Volatil — kann kippen“

(Map auf `UpgradeData`-Tags oder neue Felder `presentation_hook_key`.)

## Anti-Patterns

- Drei identische schwarze Kästen.
- Auswahl nur durch Gedächtnis (welche war geklickt?).
- Footer-CTA ohne visuelle Verbindung zur markierten Karte.
