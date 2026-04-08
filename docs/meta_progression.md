# Meta Progression Light (Slice 02)

## Ziel
Erste Langzeitmotivation über mehrere Runs, ohne Vollausbau eines Meta-Games.

## Persistente Inhalte
Gespeichert in `GameState` (`user://profile.cfg`):
- Laufstatistik (`runs_total`, `runs_won`, `best_budget`, `total_profit`, `events_seen`)
- Unlock-Container (`tracks`, `relics`, `traits`, `events`)
- begrenzte Run-History (max. 8 Einträge)

## Unlock-Trigger (aktuelle Regeln)
- **ab Run 1:** Track `kies`, Event `pre_odds`, Trait `restefresser`
- **ab 1 Sieg:** Track `karton`, Relikt `relic_book`, Event `post_bonus`
- **ab Run 2:** Relikt `relic_cork`
- **ab 10 gesehenen Events:** Event `mid_draft`
- **ab 2 Siegen:** Relikt `relic_moss`, Trait `pulkgeist`

## Wirkung im Slice
- Mid-Track-Pool in Rennen 2 basiert auf Track-Unlocks.
- Relikt-Angebote im Shop sind unlock-abhängig.
- Eventpool wird um unlock-gebundene Events erweitert.
- Titel- und Endscreen zeigen Meta-Status + History.

## Nicht im Scope
- Kein Prestige-System
- Keine dauerhafte Skill-Tree-UI
- Keine Buildverwaltung über Runs
- Keine Save-Slots
