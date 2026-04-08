# Screen Composition Rework

Vorgaben für **Layout-Hierarchie** und **Blickführung** pro zentralem Screen.

## Gemeinsame Regeln

- **Header**: Entweder **kompakt** (nur Titel + ein Meta-Chip) oder in **Run-Screens** Budget + Rennfortschritt in **einer** Zeile ohne zweites Panel (kein „doppelter“ Header).
- **Footer**: Primäraktion rechts oder zentriert über `UiFooterActionBar` — Referenzszene `action_footer.tscn` (Shop, Ergebnis); sekundär zurück.
- **Spalten**: Max. **zwei** Hauptspalten auf 1280×720; dritte Spalte nur als Sidebar &lt; 320px oder in Tabs/Stack.

---

## Title Screen

- **Oben**: Logo/Spielname (Pixel-Font, groß).
- **Mitte**: Optional Illustration oder dezentes Sprite (nicht Vollbild-Box).
- **Unten**: Primär **Start** (groß), sekundär Meta/Einstellungen in **einer** Zeile.
- **MetaStrip**: Eine Zeile `localized_main_menu_teaser()`; Details im Tooltip (`UI_TITLE_META_STRIP_TOOLTIP` + vollständige Summary/Unlocks) — wie im Code für Title + Hauptmenü.

---

## Hauptmenü

- **Hero-Bereich** (60–70 % Höhe): Motiv + Titel; kein Budget-Rennen-Block im ersten Blick.
- **Primär CTA**: „Neuer Run“ — visuell größer als andere Buttons.
- **Sekundär**: Meta, Einstellungen (kleiner, gleiche Breite oder Icon+Text).
- **Meta**: Ecke unten oder einzeiliger „Profil“-Chip mit Tooltip; **kein** zweizeiliger Statistik-Dump.

---

## Pre-Race

- **Spalte 1 (breit)**: Strecke kompakt (Name, 1–2 Tags, Mini-Visual) + **Roster** als wählbare Karten (nicht nur Scroll-Grid).
- **Spalte 2 / Haupt**: **Gewählte Assel** groß (Name, Sprite, **1** Trait-Hook, 1 Zeile „Einschätzung“).
- **Rechts / unten**: Quoten **als Zahlen + kurze qualitative Zeile**; kein zusammengeklebter `explain_odds`-Paragraph im Panel-Titel.
- **Details**: Trait-Fluff, lange Beschreibungen → Tooltip / „i“ / „Details“.

---

## Shop

- **3 Karten** nebeneinander **oder** Karussell auf kleiner Auflösung.
- Jede Karte: **Icon/Sprite**, **Rarity-Badge**, **Titel**, **1-Liner**, **Vergleichs-Hook**; Beschreibung gekürzt oder expandierbar.
- **Selected**: Rahmen + leichte Skalierung oder Glow (Pixel-konform).
- **CTA**: Deaktiviert bis erste Auswahl (optional).

---

## Ergebnis

- **Oben**: Gewinn/Verlust klar (große Typo, Stempel-Asset optional).
- **Mitte**: **Eine** Summary-Zeile + optional ausklappbar „Warum“.
- **Scroll**: Nur wenn Inhalt &gt; 50 % der View — Standardpfad ohne Scroll (siehe `docs/scroll_and_overflow_rules.md`).

---

## Meta

- Tabs oder Sidebar für „Freischaltungen“ vs. „Stats“; Stats nicht auf der ersten Ebene.
