# Prompt - Race VFX

## Ziel
Erzeuge Pixelart-taugliche Race-VFX fuer Geschwindigkeit, Kontakt mit Untergrund/Feuchtigkeit und Trait-/Stolper-Ereignisse. Effekte muessen lesbar, kurz und gameplay-orientiert sein.

## Stilbeschreibung
- kleine, praezise Effekte statt grosser Explosionen
- organisch-materialbezogen (Kies, Feuchte, Reibung)
- leicht schmuddelige Terrarium-Identitaet
- kurze Lebensdauer, klare Bewegungsrichtung

## Technische Anforderungen
- Ausgabe als transparente PNG-Sprites oder kleine Sprite-Framesets
- Pixelart-konforme Kanten (kein starkes Weichzeichnen)
- geeignet fuer Godot-2D-Partikel/AnimatedSprite2D
- optional Varianten je Effekt

## Negativvorgaben
- kein Neon-Sci-Fi-Look
- keine uebertriebenen Bloom-Explosionen
- keine Fullscreen-Effekte fuer normale Race-Events
- keine langen, milchigen Rauchflaechen

## Konkrete Ausgabeliste
1. `vfx_race_speed_trail_moss_01.png`
2. `vfx_race_wet_splash_teal_01.png`
3. `vfx_race_dust_gravel_kick_earth_01.png`
4. `vfx_race_stumble_wobble_star_yellow_01.png`
5. `vfx_race_trait_proc_pop_lime_01.png`
6. Optional Varianten mit `_02` Suffix

## Naming-Hinweise
- Prefix `vfx_race_`
- Material/Farb-Hinweis im Namen behalten
- Varianten als `_01`, `_02`, ...
- lowercase, underscore, `.png`

## Kopierbarer Prompt
Erzeuge 2D-Pixelart-Race-VFX fuer "SchlamAssel". Die Effekte muessen kurz, klar und gameplay-lesbar sein, mit organischem Terrarium-Charakter (Kies, Feuchtigkeit, Reibung, kleine Asseln). Keine Sci-Fi-Neons, keine grossen Explosionen, kein Fullscreen-VFX fuer Standardereignisse. Liefere transparente PNG-Assets mit exakt diesen Namen: vfx_race_speed_trail_moss_01.png, vfx_race_wet_splash_teal_01.png, vfx_race_dust_gravel_kick_earth_01.png, vfx_race_stumble_wobble_star_yellow_01.png, vfx_race_trait_proc_pop_lime_01.png. Optional jeweils eine Variante mit _02.
