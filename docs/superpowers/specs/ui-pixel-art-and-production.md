# Pixel-UI, Asset-Prompts und Aseprite-Produktion (SchlamAssel)

Dieses Dokument verankert **Lesbarkeit und Hierarchie** vor Dekoration, hält den **Bild-KI-Prompt** für UI-Assets bereit und liefert den **Aseprite-Solo-Workflow** für konsistente Produktion.

## Leitprinzipien (Game-UI + Pixelart)

- **Klare Hierarchie**: Primäraktionen zuerst, sekundäre Infos zurückhaltend; keine konkurrierenden „lauten“ Flächen.
- **Lesbarkeit**: ausreichend Kontrast, großzügige Innenränder für Text, keine überladenen Panel-Ränder, die den Inhalt drücken.
- **Schnelle Erkennbarkeit**: Form und Silhouette vor Farbe allein; Icons in **einheitlichen Rastergrößen**.
- **Reduktion**: lieber weniger Detail in der UI als unleserliche Pixel-Füllmasse (besonders bei 720p und skalierten Controls).
- **Terrarium-Materialität** nur, solange sie die Klickflächen nicht verwischt: **starke Trennung** zwischen Spiel-Hintergrund und interaktiver UI.

Referenzdiskussion: [Pixel-Art-UI-Lesbarkeit (Reddit)](https://www.reddit.com/r/gamedev/comments/1b84cvk/pixel_art_userinterface_for_pixel_art_games/), Icon-Form vs. Farbe: [UX Design – Icon-Guide](https://uxdesign.cc/the-ultimate-guide-to-designing-icons-f7f97afba7ff).

## Raster (Projekt, abgestimmt auf Generator + Godot)

| Kategorie        | Größe   | Begründung |
|------------------|---------|------------|
| Assel (Haupt)    | 24×24   | gut scannbar in Rennszene, skalierbar auf 40–48 px UI |
| Trait / Event    | 16×16   | Liste, Tooltips, BBCode-`[img]` |
| UI-Button        | 32×32 Basis / breiter im Layout | klarer Hit-Target nach Scale; Text oft separat |
| Panel-Hintergrund | 128×128 Kachel oder Slice | NinePatch in Godot, großzügige Content-Margins |
| Effekte          | 8×8     | Partikel, subtil halten |
| HUD-Icons        | 16–24   | einheitlich wählen und überall gleich halten |

## Bild-KI-Prompt: UI-Asset-Set (copy-paste)

```text
Erstelle ein vollständiges **2D-UI-Asset-Set in stilisiertem Pixelart** für ein Godot-4-Roguelike-Managementspiel über Asselrennen. Der Stil ist charmant, lesbar, leicht schmutzig-organisch und passend zu einem feuchten Terrarium-Setting mit Moos, Kork, Kies und warmem Lampenlicht.

## Ziel
Die UI muss auf einen Blick verständlich sein. Sie soll **nicht überdekoriert**, sondern funktional, kontrastreich und spielbar wirken. Priorität haben Lesbarkeit, klare Zustände und visuelle Hierarchie.

## Stil
- Mid-resolution Pixelart
- klare Außenkanten
- reduzierte Formen
- hoher Kontrast
- leicht organisch/terrariumhaft
- Balatro-artige Klarheit, aber mit natürlicherem, feuchterem Materialgefühl
- keine fotorealistischen Texturen
- keine zu feinen Details
- keine generischen Sci-Fi-Elemente

## Technische Anforderungen
- PNG mit transparentem Hintergrund
- getrennte Einzelassets, keine Mockups
- UI-Elemente in sauberer Frontalansicht
- konsistente Größenraster
- Buttons und Panels mit genügend Rand für Text-Overlay
- Icons klar unterscheidbar auch bei kleiner Darstellung

## Asset-Kategorien

### 1. Panels
Erstelle folgende Panels:
- Wettpanel
- Assel-Info-Panel
- Rennresultat-Panel
- Shop-/Upgrade-Panel
- Tooltip-Popup
- Relikt-Panel
- Budget-/HUD-Leiste

Materialität:
- feuchtes Holz
- Kork
- Moosrand
- altes Wettbuch-Papier
- leicht schmutzige, handgemachte Rennstall-Ästhetik

Zustände:
- normal
- hervorgehoben
- deaktiviert
- ausgewählt

### 2. Buttons
Erstelle Buttons für:
- Rennen starten
- Wette platzieren
- Sieg
- Platzierung
- Weiter
- Upgrade wählen
- Shop kaufen
- Run starten
- Zurück
- Bestätigen

Jeder Button in 4 Zuständen:
- idle
- hover
- pressed
- disabled

### 3. Icons
Erstelle ein konsistentes Set kleiner Pixelart-Icons für:
- Geld / Budget
- Wettquote
- Sieg
- Platzierung
- Geschwindigkeit
- Ausdauer
- Kurvenverhalten
- Feuchtigkeit
- Moos
- Kork
- Kies
- Hitze / Lampe
- Risiko
- Upgrade
- Relikt
- Trait
- Warnung
- Glück
- Niederlage
- Bossrennen

### 4. Trait- und Relikt-Rahmen
Erstelle Kartenrahmen / Slots für:
- gewöhnlich
- selten
- episch
- legendär

Optik:
- klar lesbare Seltenheitsunterschiede
- keine übertriebenen Effekte
- kleine dekorative Pixel-Highlights erlaubt

### 5. Marker und Overlays
Erstelle kleine Marker für:
- Favorit
- Außenseiter
- Nass-Strecke
- trocken
- Instabil
- Event aktiv
- Bonus aktiv
- Debuff aktiv
- Assel ausgewählt
- neues Upgrade

## Farbwelt
- Moosgrün
- Korkbraun
- Kiesgrau
- warmes Lampengelb
- feuchtes Violett
- dunkle Konturen
- helle UI-Highlights für Interaktion

## UI-Regeln
- starke Trennung von Hintergrund und Klickfläche
- Buttons müssen klar klickbar aussehen
- Icons dürfen nicht nur über Farbe funktionieren, sondern brauchen eindeutige Formen
- Panels brauchen groß lesbare Innenflächen für Text
- alles muss zu einem skurrilen, charmanten Assel-Rennspiel passen

## Ausgabe
Liefere alle Assets einzeln, sauber benannt, transparent, konsistent im Stil, direkt für Godot nutzbar.
Keine Szenen, keine Mockups, keine zusammengesetzten Screenshots.
```

**Praxis:** KI für Stil- und Variantenfindung, **Aseprite** für Vereinheitlichung, Outline, feste Palette und Export — siehe Workflow unten. Video zu Aseprite-Workflow: [YouTube – Aseprite / Pixel-Workflow](https://www.youtube.com/watch?v=kzzPg1RBbl0). Icon-Lesbarkeit: [YouTube – CVZPn8AwDpg](https://www.youtube.com/watch?v=CVZPn8AwDpg).

---

## Aseprite-Produktionsanleitung (Solo, Godot 4)

### 1. Canvas- und Spritegrößen

- **Assel**: 24×24 px Canvas pro Frame; Animation in einem File mit Tags `idle` (2–3f), `move` (2f), `special` (2–4f).
- **Trait / Event-Icon**: 16×16; eine Datei pro Icon oder Sheet mit Tag pro Name.
- **UI-Icons (HUD)**: ein Raster wählen (16 oder 24) und **nicht mischen**.
- **Buttons**: Arbeits-Canvas z. B. 96×32 (4 Zustände nebeneinander) oder 32×32 Einzel — Export immer **Einzelframes** mit Suffix `_idle`, `_hover`, `_pressed`, `_disabled`.
- **Panels**: 128×128 oder breiter; für NinePatch in Godot **Ränder markieren** (sich wiederholender Mittelteil).
- **Strecken / Bahn**: 32×32 Kachel.
- **Effekte**: 8×8 oder 16×16, wenige Frames.

*Warum:* Godot skaliert `canvas_items`; feste Raster erleichtern `TextureRect`, `NinePatchRect` und `ItemList`-Icons ohne unscharfe Zwischengrößen.

### 2. Dateiorganisation (Beispiel)

```
aseprite/
  characters/   moosblitz.aseprite
  icons/        trait_mooslaeufer.aseprite, ui_budget.aseprite
  ui/           panel_wett.aseprite, btn_primary.aseprite
  tracks/       moss_oval.aseprite
  effects/      water_spray.aseprite
```

**Benennung (Export):**

- Charakter: `moosblitz_idle_0.png`, `moosblitz_move_1.png` oder konsistent mit Repo: `moosblitz_idle.png` …
- UI-Button: `btn_run_start_idle.png`, `btn_run_start_hover.png`, …
- Sheet optional: `moosblitz_sheet.png` + `.json` nur wenn du in Godot `SpriteFrames` aus Atlas bauen willst.

### 3. Layer-Struktur (empfohlen)

Unten → oben:

1. `guide` (optional, Export aus)
2. `silhouette` / Maske
3. `base`
4. `shade`
5. `highlight`
6. `outline` (oder Outline pro Layer-Gruppe)
7. `fx` (glow, tropfen — sparsam)

**Sperren:** `guide` nach Setup sperren. **Duplizieren:** für Button-Zustände Basis-Layer duplizieren, nur Farbe/1px-Versatz ändern — schneller als vier komplett neue Zeichnungen.

### 4. Farbpalette (klein halten)

| Rolle        | Hex (Projekt)   |
|-------------|-----------------|
| Outline     | `#000000`       |
| Moos        | `#4A7C59`       |
| Kork        | `#8B7355`       |
| Kies        | `#6B7A8F`       |
| Lampe       | `#F4C430`       |
| Feucht      | `#7A5E9A`       |
| Terrarium   | `#2D3B45`       |
| Schatten    | `#5A4F4A`       |
| UI-Highlight| `#E8ECF0`       |

Max. **4–8 Farben pro kleinem Sprite**; UI-Panels dürfen 1–2 Neutrals extra haben, aber **nicht** pro Icon neu erfinden.

### 5. Animationsregeln

| Element        | Frames | Hinweis |
|----------------|--------|---------|
| Assel idle     | 2–3    | subtile Bewegung |
| Assel move     | 2      | Silhouette stabil |
| Assel special  | 2–4    | nur wenn sofort lesbar |
| UI hover       | 1 oder 2 | lieber Farbe+1px als Blinken |
| UI pressed     | 1      | klar dunkler |
| Event-Hinweis  | 2      | optional, sehr langsam |
| Partikel       | 3–6    | Loop kurz |

**Bewusst nicht animieren:** Panel-Hintergründe, Tooltip-Boxen, statische Icons — spart Zeit und Rauschen.

### 6. Export für Godot

- **Vertical Slice:** überwiegend **Einzel-PNGs**, Namen = `res://assets/...` im Repo.
- **Spritesheet + JSON:** sinnvoll bei vielen kleinen Frames einer Figur; in Godot `AtlasTexture` oder `SpriteFrames` generieren.
- **Aseprite-Tags:** pro Animation ein Tag → Export „Tagged Frames“ als Dateisequenz.
- **Pixelperfekt:** in Godot `canvas_items` + Texturen **Filter off** (Nearest), UI-Scale konsistent testen.
- **NinePatch:** Panel-Export mit transparenten Ecken; in Godot Ränder einstellen statt in der Textur zu raten.

### 7. Konsistenzregeln

- **Outline:** 1–2 px, durchgehend schwarz oder sehr dunkel.
- **Licht:** eine gedachte Lampe oben-rechts — Highlights dort, Schatten Gegenseite.
- **Kontrast:** UI-Textfläche immer deutlich vom Spielhintergrund getrennt (Panel/Schatten).
- **Formensprache:** runde Asseln / weiche UI vs. kantige Kork-Kacheln — bewusst, aber nicht im selben Icon mischen.
- **Hierarchie:** primärer Button heller/kräftiger, sekundärer zurückhaltend, disabled klar grau + weniger Kontrast.

### 8. Produktionsreihenfolge (Anfänger)

1. Platzhalter-Rectangles in Godot (funktionaler Loop).
2. **Asseln** (Lesbarkeit im Rennen).
3. **Trait-Icons** (Stall/Listen).
4. **Kern-UI:** primärer Button + ein Panel + HUD-Leiste.
5. **Strecken-Kacheln**.
6. **Effekte**.
7. Polish: Seltenheits-Rahmen, Marker, Hover-States.

### 9. Typische Fehler

- Zu viele Farben pro 16×16-Icon.
- Mikrodetails, die nach Scale verschwinden oder flimmern.
- Unterschiedliche Outline-Dicken zwischen Icon-Sets.
- Icons nur durch Farbe unterscheidbar (Farbenblindheit / kleine Auflösung).
- Zu viel UI-Animation → Ablenkung vom Gameplay.
- UI direkt auf „lautem“ Bahn-Hintergrund ohne Panel/Schatten.

### 10. Pre-Export-Checkliste (jedes Asset)

- [ ] Kanvasgröße = Zielgröße (kein halbes Pixel).
- [ ] Transparente Ränder geschnitten? (außer NinePatch-Zellen einheitlich.)
- [ ] Outline und Palette stimmen mit Projekt überein.
- [ ] Silhouette bei 100 % und bei 50 % UI-Skala erkennbar.
- [ ] Dateiname = Repo-Konvention / Godot-Pfad abgeglichen.
- [ ] Bei Buttons: alle vier Zustände vorhanden oder bewusst nur `normal` + `disabled`.
- [ ] Kein Text im Bitmap-Button, wenn Lokalisierung geplant (Text in Godot-Labels).

---

*Letzte Aktualisierung: 2026-04-05 — abgestimmt auf `tools/generate_pixel_assets.py` und `res://theme/game_ui_theme.tres`.*

## Verwandte Spec

- **Assel-Sprite-Sheets & AnimatedSprite2D:** [`assel-sprite-sheets-godot.md`](assel-sprite-sheets-godot.md)
