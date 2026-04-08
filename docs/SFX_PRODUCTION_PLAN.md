# SFX Production Plan - SchlamAssel

## Ziel und Scope
Dieses Dokument definiert die konkrete SFX-Produktion fuer einen solo-freundlichen Godot-4-Workflow. Fokus ist ein schneller Vertical Slice mit klaren Prioritaeten, reproduzierbarem Naming und ausreichender Variation.

## 1) SFX-Kategorien
### UI / Meta
- button_hover
- button_click
- confirm
- cancel
- error
- card_flip
- odds_reveal
- victory_popup
- defeat_popup

### Betting / Economy
- bet_placed
- payout_gain
- payout_loss
- upgrade_choose
- relic_obtain

### Race Core
- race_start
- countdown_tick
- assel_scuttle
- assel_stumble
- assel_collision
- crumb_pickup
- moisture_splash
- crowd_cheer_small
- crowd_cheer_win

### Ambience / World
- heat_lamp_buzz (loop)
- terrarium_drip (loop, optional)
- soft_room_bed (loop, optional)

## 2) Priorisierung fuer Vertical Slice
### Must-have (Slice Blocker)
1. button_hover / button_click / confirm / cancel / error
2. card_flip / bet_placed / odds_reveal
3. race_start / countdown_tick
4. assel_scuttle / assel_stumble / assel_collision
5. crumb_pickup / moisture_splash
6. payout_gain / payout_loss
7. victory_popup / defeat_popup
8. heat_lamp_buzz

### Nice-to-have (Post-Slice)
- crowd_cheer_small / crowd_cheer_win (mehr Varianten)
- terrarium_drip, soft_room_bed
- zusaetzliche UI-Microfeedback-Sounds

## 3) Produktionsreihenfolge (praxisnah)
1. **Naming + Placeholder-Files vorbereiten** (Manifest zuerst).
2. **UI Core** produzieren (schneller Feedback-Gewinn).
3. **Betting-Economy** (card_flip, bet_placed, payout).
4. **Race Critical** (start/countdown/scuttle/stumble/collision).
5. **Race Flavor** (crumb, splash, crowd).
6. **Ambience Loops** (lamp buzz, optional drip bed).
7. **Variationen und Feinschliff** (Round-Robin, Lautheitsabgleich).

## 4) Variationen pro Sound
Empfehlung nach Event-Haeufigkeit:
- **Sehr haeufig** (hover, click, scuttle, countdown): 3-5 Variationen.
- **Mittel** (confirm, cancel, stumble, collision, pickup): 2-4 Variationen.
- **Selten** (victory_popup, relic_obtain): 1-2 Variationen ausreichend.
- **Loops** (ambience): mindestens 1 sauberer nahtloser Loop, optional A/B-Variante.

## 5) Loop / One-Shot Kennzeichnung
Konvention im Manifest:
- `type: "one_shot"` fuer kurze Events.
- `type: "loop"` fuer Endlossounds.
- `loop: true/false` immer explizit setzen.

Praxis:
- UI fast immer one-shot.
- Race-Events one-shot.
- Ambience loop.
- Kurze Voicing-/Callouts optional one-shot.

## 6) Layering-Empfehlungen
### UI
- Basis: kurzer Klick/Pluck.
- Optional Layer: feuchter Mikro-Texturanteil (sehr leise).
- Fehler-Sound: tonal tiefer oder dissonanter, nie aggressiv.

### Race
- scuttle = trockener Scratch + leichter organischer Reiblayer.
- stumble = kurzer Pitch-Drop + wobble tick.
- collision = knackiger Impact + kleines Kiesgeraeusch.
- moisture_splash = spritziger Transient + kurzer Tail.

### Economy
- payout_gain = positiver tonal rising Layer + kurzer Sparkle.
- payout_loss = dumpfer Tick/Fall + schneller Ausklang.

## 7) Vermeidung von Listener Fatigue
- Keine identischen Wiederholungen bei high-frequency Events.
- High-mids (2-5 kHz) kontrollieren, besonders bei UI.
- Hover-Sounds auf sehr kurze Dauer halten.
- Maximal ein dominanter "attention sound" gleichzeitig.
- Fuer Fehler-/Warnsounds Cooldown im Code vorsehen.
- Regel: lieber kuerzer und klarer als lang und laut.

## 8) Technische Minimal-Targets
- SFX-Format: WAV (PCM 16-bit oder 24-bit), spaeter Import nach Godot.
- Sample-Rate konsistent halten (44.1 kHz oder 48 kHz, nicht mischen).
- Ziel: kurze Dateilaengen fuer UI/Race Events.
- Loudness intern konsistent, kein Limiter-Pumpen.
