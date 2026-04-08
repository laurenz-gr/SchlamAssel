# Asset Dependency Plan

## Scope
Diese Tabelle mappt neue Content-IDs auf konkrete Produktionsbedarfe fuer 2D-Pixelart und UI.

| Content-ID | Sprites | Icons | UI-Panels/Erweiterungen | Aufwand | Slice-Prioritaet | High-Impact/Low-Cost |
|---|---|---|---|---|---|---|
| `bet.top2` | 0 | 1 Wett-Icon | Wettkarte + Odds-Tooltip | S | must_have | Ja |
| `bet.underdog_win` | 0 | 1 Wett-Icon + 1 Underdog-Tag | Wettkarte + Ergebniszeile | S | must_have | Ja |
| `bet.split_checkpoint` | 0 | 1 Wett-Icon + 1 Checkpoint-Marker | Checkpoint-Timeline im Wettschein | M | must_have | Ja |
| `meta.escalation_pressure` | 0 | 2 HUD-Icons | Neue Druckleiste im HUD | M | must_have | Ja |
| `meta.moisture_cycle` | 0 | 1 Klima-Icon | Mini-Timeline/Trend-Banner | S | must_have | Ja |
| `trackmod.wet_pockets` | 1 Overlay-Tile-Set | 1 Mod-Icon | Track-Regelzeile | M | must_have | Nein |
| `trackmod.dust_lanes` | 1 Overlay-Tile-Set | 1 Mod-Icon | Track-Regelzeile | M | must_have | Nein |
| `trackmod.lamp_hotspots` | 1 Overlay-Tile-Set | 1 Mod-Icon | Track-Regelzeile + Warnbadge | M | must_have | Nein |
| `trackmod.bait_checkpoints` | 1 Koeder-Sprite | 1 Mod-Icon | Checkpoint-Label | M | must_have | Nein |
| `event.bookmaker_inspection` | 1 Event-Illustration | 1 Warn-Icon | 2-Choice-Eventdialog | M | must_have | Ja |
| `event.humidity_burst` | 0 | 1 Event-Icon | Timeline-Marker | S | must_have | Ja |
| `event.power_outage` | 0 | 1 Event-Icon | Rule-change-Banner | S | must_have | Ja |
| `special.terrarium_gauntlet` | 1 Boss-Backdrop | 1 Boss-Badge | Boss-Intro + 3-Phasen-Regelpanel | L | must_have | Nein |
| `relic.split_brain_coach` | 0 | 1 Relikt-Icon + 1 Aktiv-Icon | HUD-Aktivbutton | M | slice_2 | Nein |

## Bundle-Vorschlag
- **UI Icon Bundle A (must_have):** Wettarten + Meta-Leisten + 4 Trackmods.
- **Event Art Bundle A (must_have):** Buchmacher, Sabotage, Sponsor-Challenge.
- **Race Overlay Bundle A (must_have):** wet/dry/hot/bait Track-Overlays.
- **Boss Bundle B (slice_2):** Boss-Backdrop + Phasenbadges + Rule-Swap-Frame.
