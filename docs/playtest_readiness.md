# Playtest Readiness

## Ready-Check vor externem Playtest
- Ein kanonischer Produktflow ohne Sackgassen.
- Alle slice-kritischen Screens erreichbar.
- Pause/Abbruch/Return-to-Menu funktionieren sicher.
- Settings wirken sichtbar und persistieren.
- Keine offensichtlichen Placeholder auf kritischen Screens.

## Sichtbarkeit für Tester
- Build-Info im Main Menu (Version + Datum).
- Debug-Hinweise standardmäßig ausblenden.
- Falls Debug benötigt: klar gekennzeichnetes Dev-Overlay.

## Mindestinstrumentierung
- Laufzeit-Log: Run-Start, Pause, Endscreen, Menu-Return.
- Fehler-Toast zählt als sichtbares Testsignal.
