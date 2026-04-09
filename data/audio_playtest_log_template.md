# Audio Playtest Log (Template)

Datum: ____  
Tester: ____  
Build/Branch: ____

| # | Situation | Befund (kurz) | Schwere (1-5) | Fix-Target | Status |
|---|-----------|----------------|---------------|------------|--------|
| 1 | Main Menu Idle | | | `mix_gain_db music.*` | offen |
| 2 | Pre-Race UI Navigation | | | `mix_gain_db sfx_ui` / screen `volume_db` | offen |
| 3 | Race Countdown + Go | | | `race_presentation.gd volume_db` | offen |
| 4 | Mid-Race Events dicht | | | Event-Cooldown + Event-`mix_gain_db` | offen |
| 5 | Trait-Procs | | | Style-Mapping + Trait-`mix_gain_db` | offen |
| 6 | Finish + Result Sting | | | `duck_music_db` / `duck_ms` / Sting-`mix_gain_db` | offen |
| 7 | Shop Enter + Kartenwahl | | | `sfx_relic_*` + Shop-UI Pegel | offen |
| 8 | Betting Flow | | | Bet-Profil + Bet-`mix_gain_db` | offen |
| 9 | Special Race (Gauntlet) | | | Special Loop/Stings Pegel + Ducking | offen |
| 10 | Langtest 3 Runs | | | Variationen/Seeds + globales Mix-Tune | offen |

## Re-Test Ergebnis

- Behobene Punkte: ____
- Offen geblieben: ____
- Nächster Batch: ____
