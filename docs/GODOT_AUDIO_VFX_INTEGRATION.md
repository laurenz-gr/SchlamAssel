# Godot Audio + VFX Integration Guide - SchlamAssel

## 1) Empfohlene Ordnerstruktur
Projektweit:
- `assets_audio/music/`
- `assets_audio/stings/`
- `assets_audio/sfx/ui/`
- `assets_audio/sfx/race/`
- `assets_audio/sfx/ambience/`
- `assets_audio/voices_optional/`
- `assets_audio/placeholders/`
- `assets_vfx/race/`
- `assets_vfx/ui/`
- `assets_vfx/weather/`
- `assets_vfx/rewards/`
- `assets_vfx/transitions/`
- `assets_vfx/placeholders/`
- `data/audio_manifest.json`
- `data/vfx_manifest.json`

## 2) Dateinamen-Konvention (streng)
Schema:
- Audio: `{group}_{category}_{event}_{variant}.{ext}`
- VFX: `vfx_{category}_{event}_{color_or_style}_{variant}.{ext}`

Beispiele:
- `sfx_ui_button_hover_01.wav`
- `sfx_race_start_countdown_01.wav`
- `music_race_loop_a.ogg`
- `sting_victory_short_01.ogg`
- `vfx_race_speed_trail_blue_01.png`

Regeln:
- nur lowercase
- nur underscore, keine Leerzeichen
- zweistellige Varianten (`01`, `02`, ...)
- Loops immer mit `_loop_` markieren

## 3) Godot-Dateiorganisation
- In Godot keine duplizierten Assets in `res://`-Nebenpfaden halten.
- Alle Audioquellen ueber zentrale Loader-Map aus `audio_manifest.json` referenzieren.
- VFX-Szenen (`.tscn`) als modulare Prefabs, Texturen/Materialien in gleichen Kategorien halten.

Empfohlene Runtime-Pfade:
- `res://assets_audio/...`
- `res://assets_vfx/...`
- `res://data/audio_manifest.json`
- `res://data/vfx_manifest.json`

## 4) Audio-Busse (Mindestsatz)
- `Master`
  - `Music`
  - `SFX_UI`
  - `SFX_Race`
  - `SFX_Ambience`
  - `Stings`

Optional spaeter:
- `VO`
- `Duck_Control` (Sidechain fuer SFX-Prioritaet)

## 5) Sound-Manager-Konzept
Ein zentraler `AudioManager` sollte:
1. Manifest beim Start laden.
2. IDs auf Dateien und Meta (loop, priority, category) mappen.
3. Variationen per Round-Robin oder Random-no-repeat abspielen.
4. Kanal/BUS pro Kategorie automatisch waehlen.
5. Cooldowns fuer spam-Events (hover, error) unterstuetzen.
6. Stings als prioritaere One-Shots triggern.

## 6) Event-Naming fuer Code und Daten
Empfohlenes Event-Schema:
- `ui.button.hover`
- `ui.button.click`
- `ui.confirm`
- `ui.cancel`
- `ui.error`
- `bet.placed`
- `bet.odds.reveal`
- `race.start`
- `race.countdown.tick`
- `race.assel.scuttle`
- `race.assel.stumble`
- `race.assel.collision`
- `race.moisture.splash`
- `economy.payout.gain`
- `economy.payout.loss`
- `run.victory.popup`
- `run.defeat.popup`

VFX-Ereignisse analog:
- `vfx.race.speed_trail`
- `vfx.ui.hover_glow`
- `vfx.ui.odds_update_pulse`

## 7) Empfohlene Importformate
Audio:
- Musik/Stings: `.ogg`
- SFX: `.wav` (PCM)
- Konsistente Sample-Rate pro Projekt (44.1 kHz oder 48 kHz)

VFX:
- Pixelart-Spritesheets/Frames: `.png`
- Godot-VFX-Prefabs: `.tscn`
- Shader (falls genutzt): `.gdshader`

## 8) Looping-Hinweise
- Loop-Dateien mit sauberem Null-Crossing schneiden.
- Kein langer Reverb-Tail im Loop-Ende.
- Test in Godot mit realem Game-Mix (nicht nur Solo).
- Bei Ambience optional zwei versetzte Loops fuer weniger Hoermuedigkeit.

## 9) Triggerpunkte: Rennen, UI, Shop
### Rennen
- `race.start` beim Uebergang Countdown -> Go.
- `race.countdown.tick` auf jeder Countdown-Stufe.
- `race.assel.scuttle` in Intervallen oder an Animations-Frames.
- `race.assel.stumble/collision` ereignisgetrieben.
- `economy.payout.*` bei Ergebnisberechnung.

### UI
- Hover/Click auf Fokus- und Press-Events.
- Confirm/Cancel/Error auf Entscheidungsaktionen.
- Card-Reveal/Odds-Update beim Datenwechsel.

### Shop
- Leichtes UI-Set wie Hauptmenue.
- `upgrade_choose` und `relic_obtain` als distinct Reward-Signale.

## 10) Modulare VFX-Organisation in Godot
Empfohlene Struktur:
- `res://godot/vfx/emitters/` fuer wiederverwendbare GPU/CPU-Particle2D-Szenen.
- `res://godot/vfx/presets/race/` race-spezifische Effekte.
- `res://godot/vfx/presets/ui/` UI-spezifische Effekte.
- `res://godot/vfx/presets/rewards/` Ergebnis-/Belohnungseffekte.

Prinzip:
- Jeder Effekt als eigene kleine Szene.
- Parameter ueber Exports konfigurierbar (Farbe, Dauer, Intensitaet).
- Trigger ueber Event-ID statt hart kodierter Dateipfade.

## 11) Must-have vs Nice-to-have fuer Integration
### Must-have
- Manifest-Loader fuer Audio und VFX.
- Bus-Routing nach Kategorie.
- Event-Naming wie oben.
- Zentrale Spawn-API fuer VFX.

### Nice-to-have
- Audio-Ducking zwischen Music und kritischen SFX.
- Prioritaetsqueue fuer gleichzeitige One-Shots.
- VFX-Pooling fuer Performance-Stabilitaet.

## 12) Konkretes Scaffold im Projekt
Das Projekt verwendet nun zwei Autoload-Singletons:
- `AudioManager` (`res://scripts/managers/audio_manager.gd`)
- `VfxManager` (`res://scripts/managers/vfx_manager.gd`)

### AudioManager - Kernaufrufe
- `AudioManager.play_event("ui.button.click")`
- `AudioManager.play_event("music.race.loop", {"volume_db": -9.0})`
- `AudioManager.stop_event("music.title.loop")`
- `AudioManager.stop_events(["music.race.loop", "music.shop.loop"])`

### VfxManager - Kernaufrufe
- `VfxManager.spawn_event("vfx.ui.hover_glow", self)`
- `VfxManager.spawn_event("vfx.race.wet_splash", race_scene, {"size_px": 22.0})`
- `VfxManager.spawn_at_position("vfx.ui.payout_burst", Vector2(640, 360))`

Hinweis: Solange Dateien in `assets_audio/` oder `assets_vfx/` noch fehlen, bleiben Trigger stabil und produzieren entweder Audio-Warnungen (einmal pro Event) oder visuelle Fallback-Marker.
