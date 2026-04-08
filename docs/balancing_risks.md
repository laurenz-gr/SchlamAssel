# Balancing Risks

## Top-Risiken
| Risiko | Ursache | Fruehwarnsignal | Gegenmassnahme | Prioritaet |
|---|---|---|---|---|
| Risiko-Wetten driften zu stark ins Positive | Multiplikatoren + Odds-Booster stacken | Budget explodiert ab Rennen 4 | Harte Caps fuer Odds-Delta und Stack-Decay | must_have |
| Feuchte-Build dominiert | `trait.moisture_feeder` + `relic.condensation_jar` + Feuchte-Serie | Ueberdurchschnittliche Winrate in >50% Runs | Feuchtebonus soft-cap + Klimaserie durchmischen | must_have |
| Chaos-Build wird coinflip-frustig | Zu hohe Eventrate in `event.fan_riot` + `special.elite_risk_cup` | Hohe Run-Varianz ohne Gegenplay | Eventcap pro Rennen + minimale Reaktionszeit | must_have |
| Aufseherdruck wirkt nur als Strafe | Zu harte Trigger ohne Gegenspiel | Spieler meiden Risiko komplett | Druck-Senken aktiv anbieten (Events/Shop) | must_have |
| Zwischenzielwetten sind schwer lesbar | Unklare UI fuer Splitpunkte | Hohe Fehlwetten trotz korrekter Strategie | Checkpoint-Timeline + Tutorial-Hint | must_have |
| Sonderrennen wirken unfair | Mehrere harte Regeln gleichzeitig | Bossabbrueche ohne Lernkurve | 1 Primaerregel pro Sonderrennen + Telegraphed Swaps | slice_2 |

## Monitoring-Plan
- Telemetrie pro Run:
  - Anteil Wettartenutzung
  - Druck-Maximalstufe
  - Relikt-Pickrate
  - Durchschnittsbudget pro Rennen
  - Abbruchrennenindex
- Zielkorridore:
  - Kein Trait > 65% Pickrate bei gleicher Seltenheit
  - Keine Wettart > 55% Nutzung in Runs mit 3+ Wettoptionen
  - Boss-Clear-Rate 35-55%

## Schnelle Patch-Hebel
- Odds-Multiplikatoren in 0.05-Schritten
- Event-Spawngewichte in 5%-Schritten
- Relikt-Stack-Caps zentral im Manifest
- Aufseherdruck-Schwellenwerte getrennt nach Schwierigkeit
