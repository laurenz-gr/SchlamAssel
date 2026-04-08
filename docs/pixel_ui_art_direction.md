# Pixel-UI Art Direction (verbindlich)

## 1. Stil-Audit (Ist)

| Befund | Quelle / Symptom |
|--------|------------------|
| Generische „Flat-UI“ | `main_theme.tres`: `StyleBoxFlat` mit großen Radien (~8–10px), neutrales Blaugrau — wirkt wie Dashboard, nicht wie Stall/Terrarium. |
| Keine eingebettete Spiel-UI-Schrift | Theme ohne `default_font`; Godot-System/Default — **zu glatt** neben Pixel-Sprites. |
| Panel-Monokultur | `PanelCard` für Header, Footer, Track, Odds, Shop-Karten — **gleiche Silhouette**. |
| Text- und Statdichte | `OddsCalculator.pre_race_details_bb`, Header mit Budget+Rennen auf fast jedem Screen. |
| Scroll im Kernfluss | **Teilweise behoben:** Pre-Race `DetailsLabel` ohne Scroll-Pflicht (Kurztext + Tooltip); Result `SummaryText`/`WhyText` mit `fit_content` + `scroll_active = false` (kein Mini-Scroll in den Rich-Text-Feldern). |
| Schwache Selektion | Shop-Karten ohne sichtbares `selected`-Styling. |

## 2. Visuelle Leitlinie (Soll)

**Schlagwort**: *Schiefes Terrarium im Hinterhof-Rennstall* — handgemacht, warm, leicht schmutzig, **kontrolliert**; Lesbarkeit geht vor Retro-Nervigkeit.

- **Pixel-Kohärenz**: UI-Kanten entweder **bitmap** (Ninepatch) oder **hart begrenzte** Flats mit kleinen Radien (4–6px), keine „iOS-11“-Pille als Default.
- **Farbe**: Gedämpftes Blaugrün/Schlamm, Moos-Grün für Primäraktion, **Lampengold** (`STATE_FOCUS`) für Auswahl/Fokus — keine knalligen SaaS-Akzente.
- **Objektgefühl**: Panels wie **Holzrahmen, Kork, Papier** (Texturen später); bis dahin: unterschiedliche **Ränder/Innenlicht**, nicht identische Kästen.
- **Hierarchie**: Pro Screen **ein** Primärfokus (Hero, Karte, große Zahl), Rest Chips/Banner/Freitext.

## 3. Größte Stilbrüche (aktuell)

1. **Typografie**: System-Sans vs. Pixel-Sprites.
2. **Container**: Überall `PanelCard` — semantisch nicht unterscheidbar.
3. **Ton**: nüchterne Budget-Labels vs. charmante Spielwelt.
4. **Interaktion**: Auswahl oft nur logisch, nicht optisch.

## 4. Harte Verbote (Projekt)

- Keine dunklen Vollflächen-Boxen als **einzige** Lösung für jeden Inhalt.
- Keine Standard-Sans ohne Stilcheck.
- Keine Textwände + Scroll auf Standard-Pfaden (Menü, Pre-Race, Shop, Result, einfache Settings).
- Keine Rohstats-Flut im Hauptblick.
- Keine „vielleicht ist das selected“-Zustände.

## 5. Done when (Art-Direction-Pass)

- Verbindliche Docs: Font-, Panel-, Hierarchy-, Density-, Selection-Specs liegen vor.
- `main_theme.tres` kennt **semantische** Panel-/Card-Typen (nicht nur `PanelCard`).
- Komponenten-Szenen für Primary/Secondary/Selectable/Chip/Header/Footer existieren als **Referenz**.
- Fonts: Rolle A (UI) + optional B (Reading) **definiert** und im Theme/Ressource **anschließbar** (`font_roles`).
- Screens migrieren schrittweise von `PanelCard`-Allein-Nutzung auf die neue Hierarchie (vollständige Migration = spätere Iteration).

---

## Abschluss — Leitlinie in einem Satz

**SchlamAssel-UI liest sich wie ein kleiner Rennstall im Terrarium: warm, pixelig, mit einem klaren Fokus pro Screen — keine austauschbare Dashboard-Optik.**

## Größte Stilbrüche (aktuell)

1. System-Sans vs. Pixel-Sprites.  
2. Überall gleiche `PanelCard`-Silhouette.  
3. Budget/Stats als Erstinformation.  
4. Text- und Zahlenflut statt Chips/1-Liner.  
5. Shop/Listen ohne klares **selected**.

## 10 wichtigste Rework-Maßnahmen

1. **Font A** importieren und `font_roles.tres` → `font_ui` setzen.  
2. **Semantische Panels** nutzen (`PanelPrimary`, `CardSelectable*`, `BannerHeader`, `FooterBar`).  
3. **Hauptmenü**: Hero + keine Stat-Zeile oben.  
4. **Pre-Race**: Kurztext + Tooltips; Odds von Explain trennen.  
5. **Shop**: `UiCardSelectable` + `set_selected` für alle Karten.  
6. **Result**: Kurzform; Scroll nur bei „Details“.  
7. **HeaderBar** schrittweise durch **ScreenHeader** + Chips ersetzen.  
8. **Odds/Details**: Inset oder Streifen statt voller `PanelCard`.  
9. **Ninepatch**-Frames sobald Art feststeht.  
10. **SFX/VFX** für select/hover sparsam einfügen.

## Kleinste starke Pixel-UI-Lösung

- `font_ui` zuweisen + `CardSelectable` im Shop + Hauptmenü Meta kürzen + eine Pre-Race-Textkürzung.

## Empfohlene mittlere Lösung

- Alle Kern-Screens auf Panel-Hierarchie migrieren, `header_bar` auf Banner+Chips, Result ohne Scroll-Pflicht.

## Vollständige Zielversion

- Alle Panels als Ninepatch-Terrarium-Objekte, vollständige Controller-Navigation, komplette Text-Rewrites.

## Priorisierung (Impact / Kosten)

| Bucket | Beispiele |
|--------|-----------|
| **High / Low** | Font-Import, Theme-Variationen (erledigt strukturell), Shop-Selection-State |
| **High / Medium** | Screen-Layout-Umbauten, Text-Key-Splits |
| **High / High** | Vollständiges Ninepatch-UI-Pack, alle Screens |

## Definition of Done (dieser Art-Direction-Pass)

- Verbindliche Specs liegen (`font_system_spec`, `panel_system_spec`, …).  
- `main_theme.tres` enthält **semantische** Panel-Typen (nicht nur `PanelCard`).  
- Komponenten-Referenzen existieren (`panel_*`, `card_selectable`, `chip_label`, `screen_header`, `action_footer`).  
- `UiFontRoles` + `ThemeManager`-Hook für `font_ui`.  
- Nächster Schritt: konkrete Screen-Migration (Code) + Font-Asset.

---

## Explizit geprüft

| Frage | Kurzantwort |
|-------|-------------|
| Schrift zu Sprites? | **Nein** (bis Font A liegt). |
| Hauptmenü Spiel oder Formular? | **Tendenz Formular** — MetaStrip + Header. |
| Zu viele Boxen? | **Ja** — viele `PanelCard`. |
| Boxen entfernen? | Header als Banner, Odds als Inset, Meta als Chips. |
| Infos in Chips? | Budget, Rennindex, Rarity, Tags. |
| Lange Texte → 1-Liner? | Pre-Race + Shop + Result — siehe `pixel_ui_text_rewrite.md`. |
| Selected-State fehlt wo? | **Shop-Karten**, Roster-Zellen. |
| AI-/Template-Slop? | Gleiche dunkle Rechtecke + System-Font. |
| Stärkerer Fokus pro Screen? | Jeweils **eine** Hero-Fläche definieren (`screen_hierarchy_spec`). |

---

*Technische Details: `docs/font_system_spec.md`, `docs/panel_system_spec.md`, `docs/screen_hierarchy_spec.md`.*
