# Audio + VFX Dependency Plan

## Neue Audio-Bundles
| Bundle | Inhalt | Grund | Prioritaet |
|---|---|---|---|
| `bundle_audio_betting_expansion` | `sfx_ui_bet_top2`, `sfx_ui_bet_underdog`, `sfx_ui_bet_checkpoint` | Neue Wettarten muessen taktil unterscheidbar sein | must_have |
| `bundle_audio_event_control` | `sfx_event_inspection_knock`, `sfx_event_dark_deal`, `sfx_event_power_drop` | Evententscheidungen brauchen klaren State-Shift | must_have |
| `bundle_audio_pressure` | `sfx_ui_pressure_tick`, `sfx_ui_pressure_warning` | Aufseherdruck als dauerhafte Meta-Feedbackschleife | must_have |
| `bundle_audio_special_races` | `sting_blackout_intro`, `sting_boss_phase_shift`, `sfx_race_bait_frenzy` | Sonderrennen brauchen akustische Signatur | slice_2 |

## Neue VFX-Bundles
| Bundle | Inhalt | Grund | Prioritaet |
|---|---|---|---|
| `bundle_vfx_trackmods` | `vfx_race_wet_pocket`, `vfx_race_dust_lane`, `vfx_race_lamp_hotspot`, `vfx_race_bait_ping` | Trackmods muessen im Pixelbild sofort lesbar sein | must_have |
| `bundle_vfx_betting` | `vfx_ui_odds_shift`, `vfx_ui_checkpoint_pulse`, `vfx_ui_underdog_flare` | Neue Wettarten brauchen klares UI-Feedback | must_have |
| `bundle_vfx_pressure` | `vfx_ui_pressure_pulse`, `vfx_ui_warning_flash` | Eskalation sichtbar statt versteckt | must_have |
| `bundle_vfx_boss` | `vfx_boss_phase_wipe`, `vfx_boss_rule_swap_stamp` | Bossphasen klar telegraphen | slice_2 |

## Musik-/Sting-Bedarf
- Must-have: kein komplett neuer Loop zwingend, aber 2 neue Stings empfohlen:
  - `sting_risk_commit`
  - `sting_inspection_alert`
- Slice 2: eigener kurzer Boss-Phasen-Sting pro Rule-Swap.

## Integrationshinweis
- Alle neuen IDs in `AudioManager`/`VFXManager` registrieren.
- Fallback, wenn Asset fehlt: auf bestehende Kategorie-Fallbacks mappen (`ui.confirm`, `vfx.ui.selection_ring`).
