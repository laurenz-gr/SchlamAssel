# Vertical Slice Implementation Plan

## Zielbild
Ein vollständig spielbarer 3-Rennen-Vertical-Slice in 3 bis 5 Minuten mit klarem Kernloop:
Titel -> Pre-Race -> Wetten -> Rennen -> Resultat -> Upgrade -> nächstes Rennen -> Win/Lose -> Neustart.

## Architektur (High-Level)
- **Main-Scene als Orchestrator:** `godot/scenes/main/main.tscn` + `main.gd` steuern den Phasenfluss.
- **State-Management:** `RunState` (Run-lokale Daten) + `GameState` (globale Sessionparameter) als Autoloads.
- **UI-Grenzen:** `GuiManager` kapselt Phase-Panel-Sichtbarkeit und Übergänge; Panels bleiben separat.
- **Datenmodell über Resources:** Asseln, Traits, Tracks und Upgrades als `.tres` + Resource-Klassen.
- **Simulation getrennt:** `RaceSimulator` + `RaceScene` für nachvollziehbare, kurze Rennen.

## Phasenplan
1. **Grundgerüst:** Title, Main, State, GUI-Management, Navigation.
2. **Datenmodell:** sechs Asseln, mehrere Traits/Tracks/Upgrades, UI-lesbar.
3. **Pre-Race + Betting:** verständliche Infos, valide Wettbestätigung.
4. **Rennsimulation:** sichtbarer Ablauf, korrekte Platzierung, Event-Hooks.
5. **Result + Rewards:** nachvollziehbares Ergebnis, Auszahlung, Upgrade-Auswahl.
6. **3-Rennen-Run:** steigende Schwierigkeit, Boss-Rennen in Lauf 3, Endscreen/Restart.
7. **Polish + Stabilität:** Tooltips, kleine Transitions, QA-Checkliste, Balancing-Notizen.

## Abschlusskriterien
- kompletter Run ohne Editor-Eingriff spielbar
- Wetten/Rennen/Resultat/Upgrades funktional
- Sieg/Niederlage + Neustart vorhanden
- Dokumentation und Checklisten gepflegt
