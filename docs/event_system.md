# Event System (Slice 02)

## Ziel
Events sollen Variabilität erhöhen, ohne den Kernloop zu destabilisieren.

## Architektur
- Runtime-Events werden zentral in `godot/scripts/managers/run_event_system.gd` beschrieben.
- Das Modul kapselt:
  - Event-Datenmodell (ID, Titel-/Desc-Key, Gewicht, optionaler Unlock-Guard),
  - Auswahl (`pick_pre_race_event`, `pick_mid_race_event_kind`, `pick_post_race_event`),
  - Effektanwendung (`apply_pre_race_event`, `apply_post_race_event`).
- `RunState` hält nur die temporären Laufzeit-Effekte (keine Persistenzverantwortung).

## Event-Phasen

### Pre-Race
Wirkt vor der Wettphase und beeinflusst:
- Quote/Reward-Multiplikatoren,
- temporäre Stats der Spieler-Assel,
- Event-Chance im kommenden Rennen.

Aktuelle IDs:
- `pre_stable_tonic`
- `pre_odds_drift` (Unlock-gebunden)
- `pre_crowded_track`

### Mid-Race
Wird pro Tick durch `RaceSimulator` getriggert (track-/hazard-/event-chance-gewichtet).
Die Auswahl wird jetzt über `RunEventSystem.pick_mid_race_event_kind(...)` gesteuert.

Aktuelle IDs:
- `drop`, `heat`, `gravel`, `food`, `pack`, `draft` (`draft` per Unlock).

### Post-Race
Wirkt nach Ziel und Auszahlung:
- direkte Budgetänderung,
- oder Bonus fürs nächste Rennen.

Aktuelle IDs:
- `post_sponsor_tip`
- `post_repair_costs`
- `post_fan_bonus` (Unlock-gebunden)

## UI-Darstellung
- Pre-Race: HUD-Ankündigung mit Eventtitel + Wirkung.
- Mid-Race: laufende Renn-Announcements.
- Result: eigener Abschnitt "Event-Folgen" mit erklärenden Bullet-Reason-Lines.

## Design-Grenzen (bewusst)
- Kein persistenter Event-Stack über mehrere Runs.
- Keine separate Event-UI-Szene.
- Keine komplexe Scripting-Pipeline außerhalb GDScript.
