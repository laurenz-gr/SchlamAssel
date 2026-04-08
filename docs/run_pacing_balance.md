# Run-Pacing & Ökonomie (In-Run)

Fokus: **ein Run** (typisch 3 Rennen), nicht Meta-TW (siehe `meta_progression_economy.md`).

## 1. Run-Struktur (Referenz)

- `RACES_PER_RUN = 3`
- `START_BUDGET = 25`
- Eskalation: `race_variance_scale` steigt mit Rennindex; `race_risk` in Quoten steigt mit Index.

**Intent:** Rennen 1 — Einstieg und Lernen; Rennen 2 — Mitte; Rennen 3 — höchste Stakes/Varianz („Boss“-Gefühl, z. B. Lampenbahn in Design-Notizen).

## 2. Einkommensfluss

Primäre Quellen:

- Gewonnene Wetten (Win/Place/Extra)
- `race_temp_reward_bonus`, Post-/Pre-Events
- `next_race_budget_bonus` (verzögert)

**Zielkorridor:** Durchschnittliches Budget sollte **nicht** exponentiell wachsen — sonst keine Spannung (aktuell: Probe zeigt zu großzügige Ökonomie).

## 3. Verlusttoleranz

| Situation | Erwartung |
|-----------|-----------|
| Schlechtes Rennen 1 | Run noch mit konservativer Strategie spielbar |
| Schlechtes Rennen 1+2 | Knapp, aber noch Comeback-Pfad (nicht nur Coinflip) |
| Bankrott vor Rennen 3 | Selten bei Standardpfad (&lt; ~10 %) |

## 4. Shop- und Upgrade-Wert

Upgrades (`RunState.apply_upgrade`) verändern Fit, Odds, Relikte, Druck.

**Policy:** Kein einzelnes Shop-Angebot soll **+X % Run-Winrate** im Doppeltenstellbereich erzeugen (situativ bleiben).

## 5. Eskalation vs. Sackgasse

- **Eskalation:** Spätere Rennen = mehr Varianz + höhere Quoten-Spannen → gefühlter Anstieg.
- **Sackgasse vermeiden:** Wenn Budget nach Rennen 2 kritisch ist, müssen **nicht** nur noch All-in-Risiken „mathematisch sinnvoll“ sein — Recovery-Optionen oder erwartbare kleinere Payouts halten den Run spielbar.

## 6. Varianz pro Run

**Gesund:** 1–3 emotionale Peaks (hoch/tief), nicht jedes Rennen maximal swingy.

**Hebel:** `event_chance`, `hazards`, Druck, `rule_*` Flags.

## 7. Verknüpfung Meta

- **TW** belohnt Teilnahme auch bei Niederlage — reduziert „Alles-oder-nichts“-Frust.
- Minimum-TW bei frühem Aus (siehe Meta-Doc) verhindert „leere“ Runs.

## Messung

Siehe `data/balance_targets_manifest.json` — Budget-Pfade, Run-Länge (immer 3 Rennen bis Ende), „knapp gewonnen“-Rate.
