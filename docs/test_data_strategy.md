# Testdaten- und Fixture-Strategie

## Prinzipien

- Kleine, gezielte Fixtures statt Vollkopie der Live-Daten.
- Eine Fixture prueft genau den beabsichtigten Fall.
- Deterministische Inputs: fixe Seeds, feste Ressourcen, stabile Reihenfolgen.

## Fixture-Kategorien

- **Assels:** minimaler 2er/3er Satz (Favorit, Aussenseiter, neutral).
- **Traits:** isolierte Traits fuer Synergie- und Edge-Faelle.
- **Tracks:** je Surface-Typ mindestens ein Minimaltrack.
- **RunStates:** baseline, boosted, stress-case (viele modifier).
- **Savegames:** default, legacy, corrupt, partial.
- **Localization:** mini keyset + absichtlich fehlender Key fuer Negativtests.
- **UI-Zustaende:** PreRace ready, Race running, Result with payout, Shop with offers.

## Empfohlene Ablage

- `res://tests/fixtures/assels/`
- `res://tests/fixtures/traits/`
- `res://tests/fixtures/tracks/`
- `res://tests/fixtures/run_states/`
- `res://tests/fixtures/savegames/`
- `res://tests/fixtures/localization/`
- `res://tests/fixtures/ui_states/`

## Minimale Start-Fixtures

1. `assel_favorite.tres`, `assel_underdog.tres`
2. `track_moss_test.tres`, `track_gravel_test.tres`
3. `trait_mooslaeufer_test.tres`, `trait_pulkgeist_test.tres`
4. `run_state_default.json`, `run_state_boosted.json`
5. `profile_default.cfg`, `profile_corrupt.cfg`, `profile_legacy_v1.cfg`
6. `l10n_keys_minimal.json`

## Pflege-Regeln

- Fixture-Versionen in Dateinamen dokumentieren, wenn Format wechselt.
- Bei Produktions-Bug: reproduzierende Fixture anlegen.
- Keine stillen Fixture-Aenderungen ohne betroffene Tests zu aktualisieren.
