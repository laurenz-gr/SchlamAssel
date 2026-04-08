# Zu generierende Assets und Zielordner

## Stand (Umsetzung)

| Paket | Status |
| ----- | ------ |
| Trait-Icons (`assets/traits/`, 6× fehlende Keys) | **Erledigt** — Dateien am Repo-Root; Godot lädt über `res://assets/…` (Symlink `godot/assets`). |
| VFX (`assets_vfx/`, Manifest `data/vfx_manifest.json`) | **Erledigt** — Symlink **`godot/assets_vfx` → `../assets_vfx`** nötig; nach dem Kopieren Godot einmal öffnen (`.import`). |
| Rennbühne (Terrarium + Streckenkachel + Event-Overlays) | **Im Code eingebunden** — `GameAssetPaths` (Pfade), `race_scene.tscn` / `race_scene.gd`: `terrarium_wall`, `assets/tracks/*_tile.png` pro `TrackData.surface_type`, kurzer Flash mit `assets/race/event_*.png` bzw. `assets/effects/speed_boost.png` bei Mid-Events. |
| Assel-Master-Sheets (Qualität) | Optional höherwertig nachziehen; Dateien sind vorhanden. |
| UI-Manifest-Backlog (`data/ui_asset_manifest.json`) | Noch **nicht** als feste PNG-Pfade abgebildet — bei Bedarf später. |

---

Diese Datei bündelt **Beschreibungen und Zielordner** für die Produktion; historisch auch als Export-Checkliste genutzt.  
Technische Pfadleitung im Code: `godot/scripts/util/game_asset_paths.gd` (Asseln, UI, Traits, **Strecken, Kulisse, Event-Overlays**) und `godot/scripts/managers/vfx_manager.gd` (VFX unter `res://assets_vfx/...`).

**Hinweis:** `assets/` und `assets_vfx/` liegen am **Repo-Root**; das Godot-Projekt liegt unter **`godot/`** → Symlinks `godot/assets` und `godot/assets_vfx` auf die jeweiligen Parent-Ordner.

---

## Gemeinsamer Stil (Pflicht für alles Neue)

- **Mid-Res-Pixelart**, leicht cartoonig, **Terrarium-/Feuchte-Atmosphäre**
- **Klare dunkle Outlines**, reduzierte Palette, **kein** HD-Rauschen, **kein** Fotorealismus
- **Transparenter Hintergrund** (PNG)
- Detail-Spez Asseln/Animation: `docs/superpowers/specs/assel-sprite-sheets-godot.md`
- UI-/Trait-Icons: **24×32 px** oder **32×32 px** empfohlen; in UI skalierbar, muss bei kleiner Größe noch lesbar sein
- VFX-Sprites: kompakt (ca. **32–64 px** Kantenlänge), klare Lesbarkeit als Burst/Ring/Streifen

---

## 1. Trait-Icons (fehlend oder falscher Schlüssel)

**Zielordner:** `assets/traits/`  
**Dateiname = exakter `trait_key`** aus `godot/data/traits/*.tres` (ohne `.png` im Schlüssel).  
**Vollständiger Pfad:** `assets/traits/<trait_key>.png` → in Godot `res://assets/traits/<trait_key>.png`


| Datei (Ziel)            | Priorität | Detaillierte Beschreibung                                                                                                                                                                                                                                                                               |
| ----------------------- | --------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| `feuchtefresser.png`    | must_have | Icon für feuchte Nahrung/Feuchtigkeit: z. B. **Tropfen + kleiner Bissen/Futterhappen**, Moos- oder Schlamm-Töne (teal, oliv, braun). Nicht mit `feuchtigkeitsfan.png` verwechseln – der **Dateiname** muss `**feuchtefresser`** sein, sonst findet `GameAssetPaths.trait_texture_path` die Datei nicht. |
| `underdog_aura.png`     | must_have | **Außenseiter-/Aufhol-Energie:** dezente **Aura, kleine Flamme oder Pfeil nach oben** in warmen Kontrastfarben; symmetrisch-kompakt, kein überladenes Halbteil.                                                                                                                                         |
| `chaos_junkie.png`      | must_have | **Chaos/Wildcard:** **Zickzack, Spiral-Fragmente oder Mini-Würfel**; wirkt „unberechenbar“, bleibt aber in wenigen Pixeln erkennbar.                                                                                                                                                                    |
| `torbrecher.png`        | must_have | **Durchbruch:** **Ramme, zerbrochene Barriere oder Tor-Silhouette** mit klarer Richtung (nach vorn).                                                                                                                                                                                                    |
| `nachzuegler_turbo.png` | must_have | **Spät-Turbo:** **Rücken-Booster, Speed-Linien** oder Uhr + Blitz; Gefühl „erst hinten, dann Schub“.                                                                                                                                                                                                    |
| `staubsprinter.png`     | must_have | **Staub + Sprint:** **Staubwolke unter kleinen Bewegungsstrichen**, erdige Braun-/Sand-Töne, trocken-dynamisch.                                                                                                                                                                                         |


**Bereits vorhanden (kein neuer Bedarf für die aktuellen 12 Traits):**  
`einroller.png`, `restefresser.png`, `pulkgeist.png`, `mooslaeufer.png`, `lampenpanik.png`, `tunnelblick.png`

**Im Ordner, aber nicht per aktuellem `trait_key` verdrahtet** (optional später umbenennen oder Inhalte übernehmen):  
`feuchtigkeitsfan.png`, `korkpanzer.png`, `sprintreflex.png`, `stressresistenz.png`

---

## 2. VFX-Sprites (`data/vfx_manifest.json`)

**Basisordner:** `assets_vfx/`  
**Unterordner nach Kategorie** (vom `VfxManager` erwartet):


| Kategorie   | Zielordner (Repo)         | Godot-Pfad                      |
| ----------- | ------------------------- | ------------------------------- |
| race        | `assets_vfx/race/`        | `res://assets_vfx/race/`        |
| weather     | `assets_vfx/weather/`     | `res://assets_vfx/weather/`     |
| rewards     | `assets_vfx/rewards/`     | `res://assets_vfx/rewards/`     |
| ui          | `assets_vfx/ui/`          | `res://assets_vfx/ui/`          |
| transitions | `assets_vfx/transitions/` | `res://assets_vfx/transitions/` |


**Namenskonvention (Manifest):** `vfx_{category}_{...}_{variant}.png`

### 2.1 Race (`assets_vfx/race/`)


| Datei                                        | Event-ID                       | Priorität | Beschreibung                                                        |
| -------------------------------------------- | ------------------------------ | --------- | ------------------------------------------------------------------- |
| `vfx_race_speed_trail_moss_01.png`           | `vfx.race.speed_trail`         | must_have | **Moos-grüne Kurzstreifen** in Bewegungsrichtung (Speed-Trail).     |
| `vfx_race_wet_splash_teal_01.png`            | `vfx.race.wet_splash`          | must_have | **Splash:** 3–6 Teilchen, teal/cyan, kompakter Aufprall.            |
| `vfx_race_dust_gravel_kick_earth_01.png`     | `vfx.race.dust_gravel_kick`    | must_have | **Kies-/Erdburst:** kleine Partikel nach unten/vorne, erdig.        |
| `vfx_race_stumble_wobble_star_yellow_01.png` | `vfx.race.stumble_wobble_star` | must_have | **Stolpern:** gelber Mini-Stern oder Wobble-Chevron über der Figur. |
| `vfx_race_trait_proc_pop_lime_01.png`        | `vfx.race.trait_proc_pop`      | must_have | **Trait proc:** limettenfarbener **„Pop“** / kurze Ring-Expansion.  |


### 2.2 Weather (`assets_vfx/weather/`)


| Datei                                        | Event-ID                         | Priorität    | Beschreibung                                                                       |
| -------------------------------------------- | -------------------------------- | ------------ | ---------------------------------------------------------------------------------- |
| `vfx_weather_lamp_heat_shimmer_warm_01.png`  | `vfx.weather.lamp_heat_shimmer`  | must_have    | **Hitze unter Lampe:** warmes Amber, **subtiler Shimmer** (auch als Loop denkbar). |
| `vfx_weather_condensation_drift_teal_01.png` | `vfx.weather.condensation_drift` | nice_to_have | **Feuchte Luft:** sanfte **Tröpfchen-/Nebel-Drift**, teal-grau, ruhig.             |


### 2.3 Rewards (`assets_vfx/rewards/`)


| Datei                                    | Event-ID                     | Priorität | Beschreibung                                                |
| ---------------------------------------- | ---------------------------- | --------- | ----------------------------------------------------------- |
| `vfx_rewards_reward_sparkle_gold_01.png` | `vfx.rewards.reward_sparkle` | must_have | **Belohnung:** gold-amber **Sparkle-Burst**, kurz, positiv. |


### 2.4 UI (`assets_vfx/ui/`)


| Datei                                  | Event-ID                   | Priorität | Beschreibung                                                              |
| -------------------------------------- | -------------------------- | --------- | ------------------------------------------------------------------------- |
| `vfx_ui_card_reveal_flash_warm_01.png` | `vfx.ui.card_reveal_flash` | must_have | **Kartenflip:** sehr kurzer **warmes Aufhell-Flash**.                     |
| `vfx_ui_payout_burst_gold_01.png`      | `vfx.ui.payout_burst`      | must_have | **Auszahlung:** **münziger / goldener Burst**.                            |
| `vfx_ui_victory_burst_mint_01.png`     | `vfx.ui.victory_burst`     | must_have | **Sieg:** **Mint + warme Akzente**, kompakter Jubel.                      |
| `vfx_ui_defeat_poof_muddy_01.png`      | `vfx.ui.defeat_poof`       | must_have | **Niederlage:** weiches **braunes Poof**, kurz, nicht aggressiv.          |
| `vfx_ui_hover_glow_soft_amber_01.png`  | `vfx.ui.hover_glow`        | must_have | **Hover:** **weicher Rand-Glow** amber, kein Neon-Kragen.                 |
| `vfx_ui_selection_ring_teal_01.png`    | `vfx.ui.selection_ring`    | must_have | **Auswahl:** **teal Ring** mit leichtem Puls (oder statisch + Code-Puls). |
| `vfx_ui_odds_update_pulse_blue_01.png` | `vfx.ui.odds_update_pulse` | must_have | **Quoten-Update:** **blauer Impuls**, gut mit Zahlen Lesbarkeit.          |


### 2.5 Transitions (`assets_vfx/transitions/`)


| Datei                                         | Event-ID                          | Priorität    | Beschreibung                                                               |
| --------------------------------------------- | --------------------------------- | ------------ | -------------------------------------------------------------------------- |
| `vfx_transitions_race_intro_wipe_moss_01.png` | `vfx.transitions.race_intro_wipe` | nice_to_have | **Rennstart:** kurzer **Moos-/Grün-Wipe** (oder Masken-Gradient für Wipe). |


---

## 3. Assel-Sprites (Qualität / kein Pflicht-Neubedarf)

**Zielordner:** `assets/assels/`

Für alle **6** im Spiel genutzten Asseln existieren bereits:

- `{sprite_id}_idle.png`, `_move_1.png`, `_move_2.png`, `_master_sheet.png`

**Zu generieren nur**, wenn du die **Platzhalter-Qualität** ersetzen willst; technisch sind keine Dateien **fehlend**. Siehe Master-Sheet-Layout (6×4 Zellen, Zeilen idle/run/hit/special/win/lose) in `docs/superpowers/specs/assel-sprite-sheets-godot.md`.

---

## 4. Backdrops und Umgebung (teilweise vorhanden → ggf. neu malen oder einbinden)


| Art                            | Ziel (Repo)                             | Godot                                         | Status / Beschreibung                                                                                                                                                                                                                                             |
| ------------------------------ | --------------------------------------- | --------------------------------------------- | ----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| Zuschauer-/Menü-Hintergrund    | `assets/backgrounds/crowd_bg.png`       | `res://assets/backgrounds/crowd_bg.png`       | **Vorhanden**, im Einsatz. Optional: **höherwertiger Ersatz** im gleichen Stil.                                                                                                                                                                                   |
| Terrarium-Kulisse (Race-Bühne) | `assets/backgrounds/terrarium_wall.png` | `res://assets/backgrounds/terrarium_wall.png` | **Eingebunden** in `race_scene` (`Backdrop`, Cover-Modus). Optional: Austausch gegen höherwertige Kulisse gleichen Pfads.                                                                                                                                       |
| Streckenfliesen (Repeat)       | `assets/tracks/*.png`                   | `res://assets/tracks/…`                       | **Eingebunden** in `race_scene` (`TrackBed`, Kachel-Modus + `texture_repeat`), Zuordnung über `GameAssetPaths.track_tile_path(surface_type)`.                                                                                                                    |


---

## 5. Event- und Effekt-Overlays (Race-Viewport)

Diese PNGs liegen unter `assets/race/` bzw. `assets/effects/`. **Zusätzlich** zum VfxManager blendet `race_scene.gd` bei Mid-Events einen kurzen **EventOverlay**-Flash ein (`GameAssetPaths.race_event_overlay_path`).

**Zielordner `assets/race/`** (Beispiele): `event_bird_shadow.png`, `event_crumbs.png`, `event_gravel.png`, `event_lamp_beam.png`, `event_water.png` — jeweils **kleine, lesbare Overlays** passend zum Event-Typ (Vogel, Futter, Kies, Lampe, Nässe).

**Zielordner `assets/effects/`** (Beispiele): `collision.png`, `speed_boost.png`, `victory_firework.png`, `water_spray.png` — **Status-/Boost-/Treffer-Lesbarkeit** in Pixel, konsistent mit Race-HUD.

---

## 6. UI-Pixel-Assets (Shop/Wetten — größtenteils vorhanden)

**Zielordner:** `assets/ui/`

Bereits typisch vorhanden: `ui_odds_panel.png`, `ui_stall_panel.png`, Bet-Buttons, Relikt-Icons, `upgrade_card_bg*.png`.  
**Neue Generierung** erst sinnvoll, wenn du das UI in `data/ui_asset_manifest.json` weiter verdichtest (Logo-Rahmen, HUD-Chips, Race-Overlay-Sprites); dort sind **IDs** beschrieben, aber **keine festen finalen Dateinamen** im gesamten Manifest vereinheitlicht.

---

## Kurz-Checkliste (Export)

- [x] **6** Trait-Icons unter `assets/traits/` (Abschnitt 1)
- [x] **16** VFX-PNGs unter `assets_vfx/…` laut Manifest (Abschnitt 2; inkl. nice-to-have)
- [x] Symlinks **`godot/assets`**, **`godot/assets_vfx`**; Godot einmal geöffnet
- [x] **Terrarium + Track-Kachel + Event-Flash** in `race_scene` (Abschnitt 4 / 5)
- [ ] Optional: höherwertige Assel-Sheets, UI-Manifest-Assets, Import **Repeat** an Kachel-PNGs falls Kachel unsauber wirkt

Nach neuen PNGs: Godot öffnen oder Reimport, damit `.import` aktuell bleibt.