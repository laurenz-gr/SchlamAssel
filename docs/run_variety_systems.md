# Run Variety Systems

## System 1: Verzweigte Run-Struktur
### Knotentypen
- `race`: Standardrennen mit Trackmod-Roll.
- `elite`: hohes Risiko, erhoehte Reliktchance.
- `event`: harte Entscheidungen mit Opportunitaetskosten.
- `shop`: gezielte Build-Korrektur.
- `boss`: einzigartiger Regelmix + finale Reward-Spitze.

### Regeln
- Nach jedem Rennen 2-3 naechste Knoten sichtbar.
- Mindestens 1 sicherer und 1 riskanter Pfad, falls moeglich.
- Risikoindikator (`safe`, `balanced`, `risky`) am Knoten.

## System 2: Risiko gegen Sicherheit
- Sichere Rennen: moderate Rewards, niedrige Eventrate.
- Risiko-Rennen: volatile Mid-Race-Events, hoehere Quoten und Reliktchancen.
- Elite-Rennen optional, aber starker Build-Booster.

## System 3: Aufseherdruck (Eskalation)
- Quellen: illegale Mods, riskante Deals, wiederholte High-risk-Wetten.
- Effekte je Stufe:
  - Stufe 1: Warnung, leichte Marktverschiebung.
  - Stufe 2: zusaetzliche Kontrollevents.
  - Stufe 3: Strafkosten oder forced rule im naechsten Rennen.
- Gegenmittel: Bestechung, sichere Rennen, spezielle Events.

## System 4: Feuchte/Trocken-Serie
- Jede 3-Rennen-Serie hat Klimatrend (`wet`, `dry`, `mixed`).
- Trend beeinflusst Spawngewichte von Trackmods und Eventpool.
- Spieler sieht Trend + Restdauer im HUD.

## System 5: Sonderrennen
- `special.elite_risk_cup`: hohe Eventdichte, hoher Reward.
- `special.blackout_sprint`: eingeschraenkte Vorschau, Prioritaet auf Instinkt-Builds.
- `special.feeder_frenzy`: viele Koederinteraktionen, hoher Variance-Swing.
- `special.terrarium_gauntlet` (Boss): 3 Phasen mit Rule-Swap.

## System 6: Ressourcenknappheit
- Budget bleibt Kernressource, neu ergaenzt um:
  - `Sicherheitskapital` (durch Relikte/Ereignisse gebunden)
  - `Aufseherdruck` als soft threat resource
- Entscheidungen zwischen Rennen erzeugen echte Opportunitaetskosten.

## Integrationshinweise (Godot)
- `RunState` erweitern um:
  - `pressure_level`
  - `climate_streak_type`
  - `climate_streak_remaining`
  - `node_path_seed`
- Race-Setup erweitern um:
  - `active_track_mods[]`
  - `special_rule_flags[]`
- Betting-UI erweitern um:
  - Wettkarten fuer neue Wettarten
  - Odds-Deltas aus Traits/Relikten
