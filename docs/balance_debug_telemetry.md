# Balance — Debug & Telemetrie

## 1. Bestehende Anker

- `RunState.last_telemetry_summary` — erweiterbar für Export.
- `balance_probe.gd` — Batch-Metriken für Simulation.
- **`user://telemetry_races.jsonl`** — eine JSON-Zeile pro abgeschlossenem Rennen (Felder: `race_index`, `budget_before_payout`, `budget_after`, `stake_total`, `payout_total`, `winner_idx`, `favorite_idx`, `*_hit`, `pressure`, `place_slots`); geschrieben von `TelemetryLogger.append_race_jsonl` aus `main.gd` nach der Ergebnisberechnung.

## 2. Empfohlene Log-Felder (pro Rennen)

| Feld | Typ | Zweck |
|------|-----|--------|
| `race_index` | int | Pacing |
| `seed` | int | Repro |
| `win_prob[]` | float[] | Quotenlage |
| `favorite_idx` | int | Favoriten-Analyse |
| `winner_idx` | int | Outcome |
| `winner_was_favorite` | bool | Kalibrierung |
| `place_hit_win` / `place_hit_place` | bool | Wett-Erfolg |
| `payout_total` | int | Ökonomie |
| `stake_total` | int | ROI |
| `event_kinds` | string[] | Event-Mix |
| `budget_before` / `budget_after` | int | Budget-Pfad |
| `pressure` | int | Druck-Ökonomie |
| `active_relics` | string[] | Build-Tracking |

## 3. Aggregierte Run-Metriken

- `run_won`, `lowest_budget`, `bets_placed_by_type`

## 4. Debug-Ansichten (Wunsch)

- **Overlay:** Favoriten-`p`, Sieger, Delta `p` — nur Dev-Build.
- **CSV-Export** nach einem Probe-Run für Tabellenkalkulation.

## 5. Datenschutz

- Keine persönlichen Daten; nur Spiel-IDs und Build-Version.

## 6. Was nur der Playtest klärt

- Subjektive Fairness, „Spannung“, Zuschau-Wert — siehe `balance_playtest_questions.md`.
