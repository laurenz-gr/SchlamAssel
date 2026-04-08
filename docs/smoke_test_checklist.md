# Smoke-Test-Checkliste (schnell, vor jedem Merge)

## Ziel

In wenigen Minuten pruefen, ob das Projekt noch startet, Kernszenen ladbar sind und offensichtliche Integrationsbrueche frueh sichtbar werden.

## Pflicht-Smokes

- `load_main_ui_check.gd` laeuft headless erfolgreich.
- `ui_scene_smoke_check.gd` laedt Kern-UI-Szenen.
- `localization_utf8_guard.gd` meldet keine Encoding-Probleme.
- `localization_layout_check.gd` meldet keine harten Overflow-Blocker.
- `test_harness.gd` gibt gruen fuer Kerninvarianten.

## Ausfuehrungsreihenfolge (lokal)

1. Main/UI-Load
2. Localization-Guards
3. Schnellste Kernlogiktests (Unit-Subset)
4. Integrations-Smoke

## Zeitbudget

- Ziel: unter 5 Minuten auf Entwicklergeraet.
- Wenn laenger: suite aufteilen in `smoke-fast` und `smoke-extended`.

## Fehlerschwelle

- Smoke-Fail blockiert Merge.
- Bekannte temporaere Ausnahmen muessen in Issue + Ablaufdatum dokumentiert werden.
