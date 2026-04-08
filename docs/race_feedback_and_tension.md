# Spannung & Feedback

## Spannungsbogen (Ziel)

1. **Vorfreude** — Roster + Track-Tags (Pre-Race).
2. **Commitment** — Stakes setzen, Quoten in Worten.
3. **Live-Spannung** — Platz-Chip + Feed + sichtbare Bewegung.
4. **Release** — FinishSummary + narrative „Warum“.

## Bereits vorhanden (Simulation)

- Zufalls-Events (`RaceSimulator._trigger_random_event`) → `event_kind_emitted`.
- Varianz über `race_variance_scale`, Strecken-`event_chance`, Boss-Phasen.

## Gezielt nachzurüsten

| Moment | Feedback-Idee | Priorität |
|--------|----------------|-----------|
| Überholen | Kurzer Text „Vorbei an …“ / SFX `race.overtake` | Hoch |
| Lead change | Goldener Chip 1–2 s | Mittel |
| Finish | Freeze 0.3 s + Sting | Hoch |
| Niederlage | Gedämpfter Sting, kein Zahlenwall | Hoch |

## Balance

- Rennen soll **kurz** bleiben (wenige Dutzend `positions_updated`-Ticks bis `FINISH_LINE`) — Länge primär über Simulator-Tuning, nicht über künstliche Wartezeit.
