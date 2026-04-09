# Audio Hörtest-Plan (10 kritische Spielsituationen)

Ziel: schnelle, reproduzierbare Audio-Abnahme mit klaren Fix-Zielen.

## Ablauf

1. Spiel normal starten und pro Situation 2-3 Runs hören.
2. Pro Situation nur eine Hauptbeobachtung notieren.
3. Nach jedem Fix erneut Situation testen.

## Situationen + Fix-Targets

1. **Main Menu Idle (30s)**
- Achte auf: Langzeit-Nervigkeit, zu viel Höhenanteil, Loop-Unruhe.
- Soll: ruhig, nicht aufdringlich, Loop unauffällig.
- Fix-Target: `mix_gain_db` für `music.title.loop`/`music.ambient.terrarium.loop` in [audio_manifest.json](/Users/laurenzgruneberg/SchlamAssel/data/audio_manifest.json).

2. **Pre-Race UI Navigation (schnelles Durchklicken)**
- Achte auf: Click/Hover zu laut oder scharf.
- Soll: klare Rückmeldung ohne Ermüdung.
- Fix-Target: `mix_gain_db` für UI-SFX in [audio_manifest.json](/Users/laurenzgruneberg/SchlamAssel/data/audio_manifest.json), ggf. `volume_db` in [pre_race_screen.gd](/Users/laurenzgruneberg/SchlamAssel/godot/ui/screens/pre_race_screen.gd).

3. **Race Start Countdown + Go**
- Achte auf: Startsignal setzt sich gegen Musik/Umgebung durch.
- Soll: Countdown präzise, „Go“ dominant.
- Fix-Target: `volume_db` in [race_presentation.gd](/Users/laurenzgruneberg/SchlamAssel/godot/scripts/managers/race_presentation.gd), plus Sting/Start-`mix_gain_db` im Manifest.

4. **Mid-Race Events dicht hintereinander**
- Achte auf: Audio-Matsch, Event-SFX nicht unterscheidbar.
- Soll: jedes Event erkennbar, keine Überladung.
- Fix-Target: Cooldowns in [race_presentation.gd](/Users/laurenzgruneberg/SchlamAssel/godot/scripts/managers/race_presentation.gd) (`_mid_event_audio_*`), Event-`mix_gain_db` im Manifest.

5. **Trait-Procs im Rennen**
- Achte auf: Traits klingen zu ähnlich.
- Soll: Feucht/Trocken/Chaos klar unterscheidbar.
- Fix-Target: Re-Render über [generate_audio_via_soundgen_cli.py](/Users/laurenzgruneberg/SchlamAssel/scripts/generate_audio_via_soundgen_cli.py) (Style-Mapping), danach `mix_gain_db`.

6. **Finish + Result Sting**
- Achte auf: Result-Sting wird von Musik maskiert.
- Soll: Ergebnis-Moment klar im Vordergrund.
- Fix-Target: `duck_music_db`/`duck_ms` (Stings) in [audio_manifest.json](/Users/laurenzgruneberg/SchlamAssel/data/audio_manifest.json), Ducking-Logik in [audio_manager.gd](/Users/laurenzgruneberg/SchlamAssel/godot/scripts/managers/audio_manager.gd).

7. **Shop Enter + Kartenwahl**
- Achte auf: Shop wirkt nicht „wertig“ (zu schwache Relic/Reward-SFX).
- Soll: klarer „Purchase/Select“-Charakter.
- Fix-Target: `mix_gain_db` für `sfx_relic_*`/Shop-UI im Manifest, ggf. `volume_db` in [shop_screen.gd](/Users/laurenzgruneberg/SchlamAssel/godot/ui/screens/shop_screen.gd).

8. **Betting Flow**
- Achte auf: Bet-Sounds zu casinolastig oder zu flach.
- Soll: dezent spielerisch, aber lesbar.
- Fix-Target: Bet-`mix_gain_db` + Re-Render-Profil in [generate_audio_via_soundgen_cli.py](/Users/laurenzgruneberg/SchlamAssel/scripts/generate_audio_via_soundgen_cli.py).

9. **Special Race (Terrarium Gauntlet)**
- Achte auf: Special-Loop und Special-Stings tragen „Endgame“-Gefühl?
- Soll: spürbar größer, aber nicht clippt/überfährt.
- Fix-Target: `music_special_terrarium_gauntlet_loop` + `sfx_special_*`/`sting_special_*` `mix_gain_db`, ggf. Ducking-Tiefe.

10. **Langtest 3 komplette Runs**
- Achte auf: Audio-Fatigue, Wiederholungsgefühl, zu ähnliche Varianten.
- Soll: Variation bleibt angenehm, keine Dauerreizung.
- Fix-Target: Variationen neu rendern (Seed/Style) via [generate_audio_via_soundgen_cli.py](/Users/laurenzgruneberg/SchlamAssel/scripts/generate_audio_via_soundgen_cli.py), danach [audio_quality_report.py](/Users/laurenzgruneberg/SchlamAssel/scripts/audio_quality_report.py) + Mix-Tune.

## Schneller Fix-Loop

```bash
python3 scripts/generate_audio_via_soundgen_cli.py
python3 scripts/audio_quality_report.py --scope production
python3 scripts/tune_audio_mix_from_report.py
```
