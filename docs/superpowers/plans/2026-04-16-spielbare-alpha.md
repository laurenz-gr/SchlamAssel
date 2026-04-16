# Erste Spielbare Alpha Implementation Plan

> **For Codex:** REQUIRED SUB-SKILL: Use superpowers:executing-plans to implement this plan task-by-task.

**Goal:** Eine geschlossene Godot-Alpha-Schleife absichern: Start, Rennen, Ergebnis, Shop/Weiter, Run-Ende, Pause, Settings und Rückkehr ins Hauptmenü.

**Architecture:** Der aktive Pfad bleibt `res://ui/gui_manager.tscn` mit `UiGuiManager` und `UiRouter`. Die Alpha-Arbeit ergänzt nur fehlende Abschluss- und Abbruchpfade, ohne neue Gameplay-Systeme einzuführen.

**Tech Stack:** Godot 4.6+, GDScript, GUT-Integrationstests, bestehende Headless-Dev-Smokes.

---

### Task 1: Alpha-Flow-Gates als failing GUT-Tests

**Files:**
- Create: `godot/tests/integration/test_gui_manager_alpha_flow.gd`

**Steps:**
1. Test für Pause -> Quit-to-menu -> Confirm schreiben.
2. Erwartung: Resume-Snapshot wird gelöscht, Spiel ist unpausiert, Screen ist Hauptmenü.
3. Test für EndRun-Aktionen schreiben.
4. Erwartung: Primäraktion führt zu Meta-Fortschritt, Sekundäraktion führt direkt ins Hauptmenü.
5. GUT gezielt laufen lassen und RED bestätigen.

### Task 2: Minimaler Alpha-Abschlusscode

**Files:**
- Modify: `godot/ui/gui_manager.gd`
- Modify: `godot/ui/screens/end_run_screen.gd`
- Modify: `godot/localization/de.po`
- Modify: `godot/localization/en.po`
- Modify: `data/ui_text_manifest.json`

**Steps:**
1. In `quit_menu` den aktiven Resume-Snapshot löschen.
2. EndRun-Footer auf Primär `Meta-Fortschritt` und Sekundär `Hauptmenü` umstellen.
3. Neues `menu_requested`-Signal vom EndRun-Screen an `UiGuiManager` verbinden.
4. Übersetzungsschlüssel `UI_ACTION_MAIN_MENU` ergänzen.
5. GUT gezielt laufen lassen und GREEN bestätigen.

### Task 3: Alpha-Verifikation

**Files:**
- Modify as needed from Task 2 only.
- Modify if discovered during verification: `godot/tests/integration/test_race_scene_event_callout.gd`
- Modify if test scripts dirty the repo: `godot/scripts/dev/run_tests_local.sh`, `godot/scripts/dev/run_ui_e2e.sh`, `godot/scripts/dev/run_harness.sh`, `godot/scripts/dev/run_balance_probe.sh`

**Steps:**
1. `python3 scripts/check_ui_text_manifest.py`
2. `git diff --check`
3. Godot UI-E2E-Runner headless ausführen.
4. GUT-Tests ausführen.
5. Falls Verifikation bestehende Testdaten im Repo verändert, Test-HOME auf `/tmp` umstellen.
6. Stale Tests nur dann anpassen, wenn sie nicht mehr die aktuelle Alpha-UX prüfen.
7. Änderungen committen, wenn alle Gates sauber sind.
