# QA-Checkliste Kern-UI (manuell)

Vor einem Milestone-Release: ein Durchlauf **Tastatur**, optional **Gamepad**. Locale **DE** und **EN**.

## Allgemein

- [ ] Keine sichtbaren Überläufe bei 1280×720 (langer Text, Shop-Tags).
- [ ] Reduced Motion: in den Einstellungen aktivieren — Eintrittsanimationen (Shop, Pre-Race, …) ohne starkes Bounce.
- [ ] Audio: keine wiederholten „Datei nicht ladbar“-Warnungen in der Konsole beim normalen Durchspielen.

## Screens (`gui_manager`)

- [ ] **Titel / Hauptmenü**: Fokus durch CTAs, Zurück/Escape wie erwartet.
- [ ] **Pre-Race**: Roster wählbar; Fokus von Wett-Button nach unten zum Footer-Primärbutton; Bestätigung startet Rennen.
- [ ] **Shop**: Pfeile wechseln zwischen sichtbaren Karten; Fokus nach unten zu „Angebot nehmen“ / Zurück; Enter kauft Auswahl.
- [ ] **Ergebnis**: Kurz-Zusammenfassung lesbar; Scroll bei langem Text.
- [ ] **Einstellungen**: Lautstärke, Sprache, Motion — Werte bleiben nach Szenenwechsel erhalten (Persistenz smoke-getestet).

## Shop-Content

- [ ] Pro Karte erscheint eine **Hook-Zeile** (Außenseiter / früh / Ökonomie) passend zur Effektart, darunter gekürzte Beschreibung.

## Optional

- [ ] PNG-Snapshots aus `godot/localization_snapshots/` stichprobenartig mit Vorversion vergleichen.
