# Lokalisierung — Race-Presentation

## Quelle der Wahrheit

- `godot/localization/en.po` und `godot/localization/de.po` (projekt.godot verweist darauf).

## Neu hinzugefügte Keys (Überblick)

- `RacePresentationCopy`: `RACE_COPY_*`, `RACE_TAG_*`, `TRACK_PREVIEW_STATS_QUAL`, `ODDS_EXPLAIN_QUAL_LINE`, `UI_PRE_RACE_DETAILS_QUAL`, `RESULT_WHY_QUAL_*`, `UI_FINISH_*`, `UI_PRE_RACE_PARTICIPANTS_ROSTER`, `UI_PRE_RACE_YOUR_PICK`, `UI_TRAIT_RARITY_TIP`, `UI_RACE_YOUR_ASSEL_MARK`, `UI_RACE_LANE_PANEL_PLACEHOLDER`.

## Pflege

- Bei neuen Event-Arten: `UI_RACE_TRIGGER_*` + optional `RESULT_WHY_QUAL_EVENTS` Kontext.
- `translations.csv` im Repo ist nicht die Godot-Quelle — bei Bedarf aus `.po` exportieren, nicht manuell divergieren lassen.

Manifest: `data/race_text_manifest.json`.
