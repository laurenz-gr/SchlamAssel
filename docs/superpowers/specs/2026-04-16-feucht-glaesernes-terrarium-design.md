# Feucht-Gläsernes Terrarium Design

## Ziel
Der erste UI-Eindruck soll klar als feuchtes Glas-Terrarium lesbar sein: beschlagene Scheiben, Wasserperlen, warmes Lampenlicht, Moos-/Kork-/Kiesboden und eine kleine beobachtete Rennwelt.

## Scope
Dieser Slice umfasst Title/Main Menu, Race Offer Select und Race Screen. Shop, Result und Meta folgen später, sobald die visuelle Richtung im Kernfluss trägt.

## Visuelle Richtung
- Primärgefühl: feucht-gläsernes Terrarium, nicht Hinterhof-Rennstall.
- Panels: beschlagene Glasscheiben oder Terrarium-Etiketten statt Papier-/Pinboard-Karten.
- Rennen: Bahn liegt sichtbar im Terrariumboden; Events wirken als physische Terrarium-Phänomene.
- Farbe: kühle Glas-/Teal-Töne, Moosgrün, dunkler feuchter Boden, warmes Lampengold als Akzent.
- Textdichte bleibt knapp; Atmosphäre entsteht über Bühne, Material und Icons.

## Asset-Bedarf für den ersten Slice
- `terrarium_glass_bg.png`: globaler Glas-/Kondensationshintergrund.
- `terrarium_race_backdrop.png`: Rennkulisse mit feuchter Erde, Glaswand und Lampenlicht.
- `ui_glass_panel.png`: wiederverwendbares NinePatch-Panel für Glasscheiben.
- `ui_glass_panel_selected.png`: selektierter Kartenzustand mit Lampengold/Feuchteakzent.
- `ui_glass_label.png`: kleine Glasetiketten/Chips.

## Umsetzung
1. Assets als stilisierte Pixel-PNGs erzeugen, bewusst niedrig aufgelöst und kachel-/paneltauglich.
2. Theme um Glas-Panel-Variationen ergänzen, ohne bestehende semantische Paneltypen zu entfernen.
3. Globalen GUI-Hintergrund auf Glas-Terrarium wechseln.
4. Title/Main Menu Hero stärker als Terrarium-Fenster gestalten.
5. Race Offer Select von Pinboard-Karten zu Glas-Rennangeboten migrieren.
6. Race Screen mit neuer Backdrop-Grafik, größerer Bühne und reduzierter Dashboard-Wirkung stärken.

## Erfolgskriterium
Ein Screenshot der drei Screens muss ohne Lesen langer Texte in wenigen Sekunden nach Terrarium, Feuchtigkeit und Asselrennen aussehen.
