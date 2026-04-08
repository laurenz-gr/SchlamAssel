# Localization Dependency Plan

## Key-Style
- Weiterhin `UPPER_SNAKE_CASE` gemaess `docs/translation_key_styleguide.md`.
- Neue Domaenenpraefixe:
  - `BET_*` fuer Wettarten
  - `TRACKMOD_*` fuer Streckenmodifikatoren
  - `SPECIAL_*` fuer Sonderrennen
  - `META_*` fuer Eskalationssysteme

## Neue UI-Texte (must_have)
- `UI_NODE_RISK_SAFE`, `UI_NODE_RISK_BALANCED`, `UI_NODE_RISK_RISKY`
- `UI_PRESSURE_LABEL`, `UI_PRESSURE_LEVEL_%d`
- `UI_CLIMATE_STREAK_LABEL`, `UI_CLIMATE_STREAK_REMAINING`
- `UI_BET_TYPE_TOP2`, `UI_BET_TYPE_UNDERDOG`, `UI_BET_TYPE_CHECKPOINT`
- `UI_BET_ODDS_DELTA_POSITIVE`, `UI_BET_ODDS_DELTA_NEGATIVE`
- `UI_SPECIAL_RULE_ACTIVE`, `UI_SPECIAL_RULE_PHASE`
- `UI_EVENT_CHOICE_ACCEPT`, `UI_EVENT_CHOICE_DECLINE`

## Neue Content-Keys
- Traits: 12x `*_NAME`, 12x `*_DESC`
- Relikte: 9x `*_NAME`, 9x `*_DESC`
- Events: 8x `EVENT_*_TITLE`, 8x `EVENT_*_DESC`, optional `EVENT_*_OPTION_A/B`
- Trackmods: 5x `TRACKMOD_*_NAME`, 5x `TRACKMOD_*_DESC`
- Wettarten: 4x `BET_*_NAME`, 4x `BET_*_DESC`
- Sonderrennen: 4x `SPECIAL_*_NAME`, 4x `SPECIAL_*_DESC`
- Meta: 2x `META_*_NAME`, 2x `META_*_DESC`

## Uebersetzungsaufwand (DE/EN)
- Neue Keys gesamt: ca. **118-132** (je nach Event-Optionstexten).
- Empfohlene Reihenfolge:
  1. UI + Wettarten + Meta
  2. Events + Sonderrennen
  3. Traits/Relikte Tooltips

## QA-Risiken
- Platzhalter in Wett-/Druck-Strings konsistent testen (`%d`, `%.1f`).
- Lange Reliktbeschreibungen auf kleinen HUD-Breiten umbrechen.
- Event-Optionen in beiden Sprachen gleichwertig eindeutig halten.
