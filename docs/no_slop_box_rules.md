# No Slop Box Rules

## Was eine „Slop Box“ ist

- Großes dunkles Rechteck mit **wenig Struktur** und **kein** semantischer Unterschied zu Nachbarn.
- Karte, die **nur** Text trägt, aber **keine** Hierarchie / keine Interaktion ausdrückt.
- **Box-in-Box-in-Box** ohne Grund.

## Verboten

- Identische `PanelCard`-Silhouette für alles (Header, Footer, Content, Odds).
- Scroll-Container, um **Layout-Fehler** zu verstecken (Kernscreens).
- Vollflächige dunkle Panels **ohne** Inhaltshierarchie oder ohne Fokus.

## Ersetzen durch

- **Sektionstitel** frei stehend (mit Shadow/Outline auf BG).
- **Banner** (nur horizontaler Träger) statt Vollbox.
- **Chips** für Meta-Zahlen.
- **Ein** Primärpanel statt drei kleiner gleichwertiger Boxen.

## Scroll

- Nur bei **Listen** (Meta-Unlocks), **lore** optional, **Logs** — nicht für Pre-Race-Standardtexte.
- Wenn Text nicht passt: **kürzen** oder **More** — nicht scrollen als Default.

## Checkliste pro Screen

1. Gibt es **einen** klaren visuellen Fokus?
2. Wie viele volle Panels? (Ziel: ≤2 unterschiedliche semantische Typen sichtbar.)
3. Kann eine Box durch **Banner + Chips** ersetzt werden?
4. Ist **selected** überall eindeutig?
