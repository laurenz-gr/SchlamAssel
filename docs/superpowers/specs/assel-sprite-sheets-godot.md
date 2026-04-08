# Assel-Sprite-Sheets für Godot 4 (Aseprite → Export → AnimatedSprite2D / SpriteFrames)

Dieses Dokument ergänzt die UI-Produktion (`ui-pixel-art-and-production.md`) um **Charakter-Animationen**: kleine, lesbare Zyklen, Godot-taugliche Sheets und den **Bild-KI-Prompt** inkl. strenger Zusatzzeile.

## Warum kleine Animationen

Bei **24×24** (oder 32×32) zählen **Silhouette und wenige Frames** mehr als Detailreichtum — viele Frames verteuern Produktion und können die Lesbarkeit verschlechtern. Siehe [Animation Brief – Waterwitch RPG Studio](https://waterwitchrpgstudio.com/animation-brief).

**Godot-Standard** für Raster-Animation: `SpriteFrames` + `AnimatedSprite2D` (oder manuelles Atlas-Slicing). Überblick: [Godot 2D-Sprite-Animation](https://docs.godotengine.org/en/stable/tutorials/2d/2d_sprite_animation.html). Video-Workflow: [YouTube – mhtxlEzSzdI](https://www.youtube.com/watch?v=mhtxlEzSzdI). Zusätzlich: [YouTube – Pa9m8U6umDc](https://www.youtube.com/watch?v=Pa9m8U6umDc) zu sauberen Sheets.

## Projekt-Status (SchlamAssel)

| Element | Pfad / Hinweis |
|---------|----------------|
| Master-Sheet (Platzhalter) | `assets/assels/{sprite_id}_master_sheet.png` — **6 Zeilen × 4 Spalden** à **24×24 px** |
| Einzel-Frames (Legacy) | `assets/assels/{id}_idle.png`, `move_1.png`, `move_2.png` |
| Godot-Hilfsklasse | `scripts/util/assel_master_sheet.gd` (`AsselMasterSheet`) — Zellgröße, Zeilen-Indices |
| Rennszene (Control-UI) | `RacerAsselView` nutzt **AtlasTexture** aus dem Master-Sheet für die **Run-Reihe** (Zeile 1) |

Für eine reine **Node2D-Rennwelt** kannst du dieselben PNGs in den Editor importieren, **SpriteFrames** anlegen und `AnimatedSprite2D` verwenden — Layout und Benennung sind darauf vorbereitet.

### Master-Sheet-Reihen (Aseprite-Tags)

| Zeile | Tag (empfohlen) | Frames genutzt | Anmerkung |
|-------|-----------------|----------------|-----------|
| 0 | `idle` | 3 + Pad (4. = Kopie) | ruhiger Loop |
| 1 | `run` | 4 | Scuttle / Lauf |
| 2 | `hit` | 4 | Stumble (Generator: leicht verschoben) |
| 3 | `special` | 4 | Roll / Spezial |
| 4 | `win` | 4 | Triumph (3 sinnvoll + Pad) |
| 5 | `lose` | 4 | Exhausted (2 sinnvoll + Pad) |

**Hinweis:** Der **Python-Generator** füllt Zeilen mit Varianten der bestehenden `idle`/`move`-Kunst — als **struktureller Platzhalter**, bis echte Kunst in Aseprite nachzieht.

---

## Bild-KI-Prompt: Sprite-Sheets (copy-paste)

```text
Erstelle ein vollständiges Set an **2D-Pixelart-Sprite-Sheets** für ein Godot-4-Roguelike-Managementspiel über Asselrennen. Die Assets sollen direkt für den Import in Godot geeignet sein und in Aseprite sauber organisiert werden können.

## Ziel
Es werden animierte Assel-Charaktere für Rennen benötigt. Die Figuren müssen in kleiner Größe sehr gut lesbar sein und sich auf einer Rennbahn sofort unterscheiden lassen. Priorität haben:
- klare Silhouetten
- geringe Detaildichte
- starke Formunterschiede
- einfache, charmante Animationen
- konsistente Sprite-Sheet-Struktur
- Godot-tauglicher Export

## Stil
- charmantes Mid-Res-Pixelart
- leicht cartoonig
- organisch-feuchte Terrarium-Atmosphäre
- klare schwarze oder sehr dunkle Outlines
- reduzierte Farbpalette
- keine fotorealistischen Details
- keine überkomplexen Effekte
- kein hochaufgelöstes HD-Pixelart
- keine unsauberen AI-Texturen

## Technische Spezifikationen
- Hauptspritegröße pro Assel: **24x24 Pixel** oder **32x32 Pixel**
- transparenter Hintergrund
- jede Animation in klarer Frame-Folge
- einheitlicher Ursprungspunkt / Anchor
- Sprite-Sheets sollen sauber in Godot importierbar sein
- Layout muss sich für `AnimatedSprite2D` / `SpriteFrames` eignen
- gleichmäßiger Frame-Abstand / Padding
- konsistente Reihen oder getrennte Sheets pro Animation

## Figuren
Erstelle folgende 6 Assel-Archetypen als klar unterscheidbare Charaktere:

1. **Moosblitz**
- hellgrün
- leicht, flink, moosig
- schnelle Silhouette
- länglicher Rücken

2. **Kork-Karl**
- braun
- schwer, robust, korkartige Rückenplatten
- breitere Form

3. **Kies-Käthe**
- grau-braun
- kompakt, steinig, bodennah
- etwas kantigere Form

4. **Kugelmax**
- rundlich, einrollbar
- metallisch-grau
- defensiver Panzer-Look

5. **Schwarm-Susi**
- schlanker, antennenbetont
- leicht bläulich
- sozialer, nervöser Eindruck

6. **Tröpfel-Toni**
- violett-dunkel
- feucht, tropfenartig
- weichere Formensprache

## Benötigte Animationen pro Assel
Erstelle für jede Assel diese Animationen:

### 1. Idle
- 2 bis 3 Frames
- leichte Fühlerbewegung
- kleines Körperwippen
- ruhiger Loop

### 2. Run / Scuttle
- 4 Frames
- klar lesbare Laufbewegung
- keine übertrieben komplexen Beinzyklen
- Fokus auf Gesamtbewegung statt Mikrodetails

### 3. Hit / Stumble
- 2 bis 3 Frames
- kurzer Rückstoß oder Wackler
- lesbar als negativer Event-Moment

### 4. Roll / Special
- 2 bis 4 Frames
- besonders wichtig für Kugelmax, aber für alle als universelle Spezialaktion interpretierbar
- kann defensive Reaktion, Panik, Boost oder Einkugeln darstellen

### 5. Win
- 2 bis 3 Frames
- kleine Triumphbewegung
- Fühler hoch, Hüpfer oder Glanzmoment

### 6. Lose / Exhausted
- 2 Frames
- erschöpft, flach, langsamer, Antennen hängen

## Sprite-Sheet-Anordnung
Bitte strukturiere die Sheets so, dass sie direkt in Aseprite und Godot nutzbar sind.

Bevorzugte Varianten:
- entweder **ein separates Sprite-Sheet pro Animation pro Charakter**
- oder **ein Master-Sheet pro Charakter**, geordnet in Reihen:
  - Reihe 1 = idle
  - Reihe 2 = run
  - Reihe 3 = stumble
  - Reihe 4 = special
  - Reihe 5 = win
  - Reihe 6 = lose

Wichtig:
- alle Frames exakt gleich groß
- gleichmäßiges Padding
- transparente Hintergründe
- keine zusammenmontierten Mockups
- keine Perspektivwechsel zwischen Animationen

## Dateibenennung
Nutze diese Struktur:

- moosblitz_idle_sheet.png
- moosblitz_run_sheet.png
- moosblitz_hit_sheet.png
- moosblitz_special_sheet.png
- moosblitz_win_sheet.png
- moosblitz_lose_sheet.png

entsprechend für alle anderen Asseln.

Falls ein Master-Sheet verwendet wird:
- moosblitz_master_sheet.png
- kork_karl_master_sheet.png
- kies_kaethe_master_sheet.png
- kugelmax_master_sheet.png
- schwarm_susi_master_sheet.png
- troepfel_toni_master_sheet.png

## Aseprite-Kompatibilität
Das Ergebnis soll so aufgebaut sein, dass man es in Aseprite sinnvoll mit Tags organisieren könnte:
- idle
- run
- hit
- special
- win
- lose

Die Animationen sollen für einen späteren Export nach Godot vorbereitet wirken.

## Godot-Kompatibilität
Die Sheets müssen für folgenden Workflow geeignet sein:
- Import in Godot 4
- Nutzung mit AnimatedSprite2D
- Anlegen von SpriteFrames
- Frame-Slicing ohne manuelle Korrekturen
- pixelperfekte Darstellung
- konsistente Größen über alle Figuren hinweg

## Farb- und Formregeln
- jede Assel braucht eine klare Primärfarbe
- die Form muss wichtiger sein als kleine Texturdetails
- Antennen, Rückenform und Panzersegmentierung sollen als Hauptunterschiede dienen
- Farben dürfen unterstützen, aber nicht die einzige Unterscheidung sein
- Outlines konsistent
- Lichtquelle konsistent
- Kontrast hoch genug für kleine Darstellung

## Was vermieden werden soll
- zu viele Farben
- zu feine Beine oder Mikrodetails
- realistische Insekten-Textur
- unsaubere AI-Artefakte
- unterschiedliche Maßstäbe zwischen Figuren
- überanimierte Zyklen
- verwischte Kanten
- Hintergrundgrafik innerhalb der Sprite-Sheets

## Ausgabe
Liefere ausschließlich:
- einzelne, sauber exportierte Sprite-Sheets
- transparente PNG-Dateien
- konsistente Größen
- spielfertige Assets

Keine Mockups, keine Kompositionen, keine UI, keine Hintergründe.
Fokus vollständig auf spielbare, animierbare Assel-Sprites für Godot.
```

### Strenger Zusatz (wenn die KI „Konzeptkunst“ statt Sheet liefert)

```text
orthographic side view, pixel perfect grid, no background, no perspective, no concept art, exact spritesheet layout
```

---

## Empfohlene Pipeline

1. **KI:** Stil, Silhouette, erste Frames (mit strengem Zusatz oben).  
2. **Aseprite:** auf Raster zwingen, Outlines vereinheitlichen, Tags setzen, Export. [Aseprite-Workflow-Video](https://www.youtube.com/watch?v=kzzPg1RBbl0)  
3. **Godot:** Import → `SpriteFrames` / `AnimatedSprite2D` oder Atlas wie im Projekt. [Offizielle Doku](https://docs.godotengine.org/en/stable/tutorials/2d/2d_sprite_animation.html)

---

*Abgestimmt auf `tools/generate_pixel_assets.py` (`gen_assel_master_sheets`) und `AsselMasterSheet` im Godot-Projekt.*
