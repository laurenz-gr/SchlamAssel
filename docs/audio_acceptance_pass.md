# Audio Abnahme-Pass (automatisiert)

- Scope: `production`
- Assets im Produktionsset: `59`
- Loop-Assets: `1` (`music_special_terrarium_gauntlet_loop`)
- Audio-QA Errors/Warns: `0/0`

## Verdrahtung im Spiel (Batch)
- Mid-Race Events triggern jetzt Trackmod- und Trait-SFX in `race_presentation.gd`.
- Pre-Race Event-Strip triggert Event-SFX/Stings in `pre_race_screen.gd`.
- Post-Race Events triggern Event-SFX/Stings in `gui_manager.gd`.
- Special-Race nutzt `music_special_terrarium_gauntlet_loop` im Race-Screen.
- Shop-Auswahl/Kauf spielt offer-spezifische SFX in `shop_screen.gd`.

## Offen für finalen Hörentscheid
- Subjektiver Spaßfaktor und Fatigue (Langtest 3 Runs).
- Feintuning von Ducking-Tiefe/Timing pro Sting in echtem Gameplay.
- Feinschliff einzelner Timbres (falls gewünschte Material-Anmutung noch fehlt).
