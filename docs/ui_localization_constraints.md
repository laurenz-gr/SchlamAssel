# UI Localization Constraints (DE/EN)

## Ziel
UI soll in Deutsch und Englisch ohne abgeschnittene Texte, Layoutbruch oder Bedeutungsverlust funktionieren.

## Grundregeln
- Alle sichtbaren Texte ueber Translation-Keys (`tr("KEY")`).
- Kein Text baked in Bitmaps.
- Keine String-Konkatenation fuer vollstaendige Saetze im Script.
- Platzhalter konsistent (`%d`, `%.1f`, `%s`) und pro Sprache testbar.

## Laengenbudget pro Komponente (Richtwerte)
- Button Primary: 14-20 Zeichen (DE eher 16-22)
- Button Secondary: 10-16 Zeichen
- Tab-Label: 8-14 Zeichen
- Card-Titel: 18-28 Zeichen
- Card-Kurzbeschreibung: 45-90 Zeichen
- Tooltip Basic: 70-120 Zeichen
- Tooltip Extended: 180-360 Zeichen
- HUD-Label: max. 24 Zeichen

## Kritische Stellen mit hohem Risiko
- Betting-Panel CTA und Wettartenlabels
- Result-Panel mit langen Erklaerzeilen
- Shop-Cards mit Relikt-/Trait-Beschreibungen
- Unlock-/Meta-Tabs bei langen Zielnamen
- Settings-Liste (Audio-/Input-Optionen)

## Layout-Strategien fuer DE/EN
- Buttons: horizontal expand erlauben, Mindestbreite + Maximalbreite setzen.
- Labels: `autowrap_mode` fuer Fliesstext, aber nicht fuer kurze CTA falls moeglich.
- Tooltips: dynamische Groesse mit max. Breite/Hoehe + Scroll fallback.
- Numerik strikt getrennt, damit Satzbau je Sprache frei bleibt.

## Zeichen und Encoding
- UTF-8 fuer Umlaute (`ae`/`oe`/`ue` optional nur in technischen IDs).
- Godot Font muss `äöüÄÖÜß` sicher enthalten.
- Falls Font Glyph fehlt: expliziter Fallback-Font im Theme.

## Key-Namensschema (UI)
- `UI_*` fuer allgemeine UI
- `HUD_*` fuer HUD
- `TOOLTIP_*` fuer Tooltips
- `STATE_*` fuer Statusmeldungen
- `ACTION_*` fuer Verben/CTAs

## Copy-Regeln fuer Uebersetzbarkeit
- Kurze, klare Verben.
- Keine Wortspiele in kritischen Handlungs-CTAs.
- Mechanikbegriffe konsistent halten (nicht mehrere Synonyme fuer dasselbe System).

## Test-Matrix
Pflichttests:
1. `de` @ 1280x720
2. `en` @ 1280x720
3. `de` @ 960x540
4. `en` @ 960x540

Pass, wenn:
- keine abgeschnittenen Texte
- keine ueberlappenden Labels
- keine unlesbaren Tooltip-Bloecke
