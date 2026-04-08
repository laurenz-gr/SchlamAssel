# Teststruktur (`res://tests`)

## Ordner

- `res://tests/unit/` - reine Logiktests.
- `res://tests/integration/` - Zusammenspiel mehrerer Systeme.
- `res://tests/smoke/` - sehr schnelle Ladevorgang-/Flow-Smokes.
- `res://tests/regression/` - reproduzierte Bugfaelle.
- `res://tests/fixtures/` - kleine, kontrollierte Testdaten.
- `res://tests/helpers/` - Test-Hilfsfunktionen (Seed, Builder, Parser).
- `res://tests/data_validation/` - Content- und Localization-Validatoren.

## Namensschema

- Testdatei: `test_<system>_<behavior>.gd`
- Testfall-ID in Kommentar: `# Covers: OD-001`

## Ausfuehrung (lokal)

- GUT-Tests: `./scripts/dev/run_tests_local.sh gut`
- Dev-Smokes: `./scripts/dev/run_tests_local.sh smoke`
- Validatoren: `./scripts/dev/run_tests_local.sh validate`
- Alles: `./scripts/dev/run_tests_local.sh all`

## GUT installieren

1. In Godot: AssetLib -> "GUT" installieren (nach `res://addons/gut`).
2. Alternativ als Submodule/Copy nach `godot/addons/gut`.
3. Danach `./scripts/dev/run_tests_local.sh gut` ausfuehren.

## Hinweis

Die bestehenden Skripte unter `res://scripts/dev/` bleiben Teil der Smoke-Schicht und werden bewusst weiterverwendet.
