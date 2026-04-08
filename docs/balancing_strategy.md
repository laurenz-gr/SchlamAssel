# Balancing-Strategie (Rennen & Wetten)

Dieses Dokument ist die **übergeordnete Leitlinie** für Balance-Arbeit in SchlamAssel. Technische Faktoren und Konstanten sind in `race_balance_model.md`, `odds_and_payout_model.md` und den Manifesten unter `data/` verfeinert.

## 1. Balancing-Philosophie

- **Fairness vor Chaos:** Zufall erzeugt Spannung, nicht willkürliche Run-Kills. Schwere negative Ketten brauchen Gegenangebote (Shop, Events, lesbare Ursachen).
- **Lesbarkeit vor Simulationsfetisch:** Spieler sollen *warum* Favorit, Außenseiter oder Mittelfeld gewonnen hat grob verstehen — nicht jedes Mikro-Detail der Simulation.
- **Situative Stärke:** Traits, Strecken, Relikte und Events sollen **kontextstark** sein, nicht in jedem Run optimal.
- **Kontrollierter RNG:** Rauschen in Quoten (`BASE_NOISE`) und Tick-Varianz (`race_variance_scale`) bleiben in definierten Korridoren; seltene High-Impact-Momente sind telegraphiert oder capped.
- **Risk/Reward reizvoll, nicht ruinös:** Riskante Wetten und Nodes dürfen spürbar belohnen, dürfen aber nicht die einzige „richtige“ Strategie sein und nicht den Run früh ohne Comeback-Pfad beenden.
- **Außenseiter & Favoriten:** Außenseiter sollen gelegentlich glänzen; Favoriten sollen oft plausibel stark wirken, aber nicht langweilig sicher.

Balance ist bewusst **Mischung aus Modell, Simulation und Playtest** — reine Mathematik ersetzt nicht das Gefühl von Spannung und Kontrolle.

## 2. Kernmetriken (Zielkorridore)

Alle Werte sind **Arbeitsziele** mit kurzer Begründung; Messung über `balance_probe` / Telemetrie / Playtests (siehe `balance_playtest_plan.md`).

| Metrik | Zielkorridor | Begründung |
|--------|----------------|------------|
| Run-Winrate (erfahrene Spieler, Slice) | 35–55 % | Genug Härte für Roguelike-Identität, genug Erfolge für Motivation (vgl. `balancing_notes.md`). |
| Favoriten-Siegquote (stärkste `win_p` pro Rennen) | ca. 28–42 % | Unter „realistischem“ Pferderennen, über reiner Lotterie: Lesbarkeit + Upsets. |
| Außenseiter-Sieg (`win_p` &lt; 0.12) | ca. 4–12 % pro Rennen | Momentum für Story/Spannung, nicht Dauer-Gläserne-Kugel. |
| Erwarteter ROI Platzwette (ohne Exploit) | 0.85–1.05 über viele Rennen | Nicht dauerhaft &gt;1.2 (aktuell zu hoch laut Probe — siehe `balancing_notes.md`). |
| Bankrott vor Rennen 3 | &lt; 8–12 % bei Standardpfad | Frustkappe; Risikopfade dürfen höher sein, müssen aber opt-in sein. |
| Varianz „gesund“ pro Run | 1–3 harte Momente, nicht 6 | Roguelike-Identität ohne Coinflip-Gefühl. |

Meta-Ökonomie (TW) bleibt in `meta_progression_economy.md`; Run-Budget ist **kurzfristige Überlebensressource**, TW **langfristiger Fortschritt**.

## 3. Größte aktuelle Balance-Risiken

Aus Code + Probes (`docs/balancing_notes.md`, `docs/balancing_risks.md`):

1. **Ökonomie zu großzügig / Place-ROI zu hoch** — Runs enden fast nie verloren; Platzwetten überperformen.
2. **Favoriten unterrepräsentiert in der Simulation** vs. Quoten-Erwartung — Feld wirkt sehr breit; Vorhersagbarkeit leidet.
3. **Feuchte-/Trait-Stacks** (`moisture_fit_bonus`, `relic_fog_sprayer`, Feuchtetraits) können situativ dominieren.
4. **Event-„none“-Anteil** — zu viele ähnliche Läufe, weniger narrative Differenzierung.
5. **Risk-Stacks** (Odds-Multiplikatoren + Bookmaker + Außenseiter-Bonus) ohne harte Caps → Budget-Explosion möglich.

Details und Gegenmaßnahmen: `dominant_strategy_risks.md`, `data/balance_risks_manifest.json`.

## 4. Kleinste sinnvolle Balance-Verbesserung

**Eine isolierte Änderung mit hohem Signal:**  
Place-Auszahlung oder `place_probabilities_from_win`-Gewichtung so anpassen, dass **Place-ROI** aus Auto-Proben in den Korridor **0.85–1.05** fällt (z. B. geringerer effektiver `place`-Multiplikator oder strengere Platzlogik bei kleinen Feldern).  
Nur **ein** Hebel pro Iteration messen, dann erneut 120+ Probes.

## 5. Mittelfristiges Balancing-Modell

1. **Schicht 1 — Wahrscheinlichkeiten:** `OddsCalculator.base_performance` → softmax (`win_probabilities`).
2. **Schicht 2 — Quoten:** `decimal_odds_from_prob` (Overround) × Run-Mods (`main.gd` `_recompute_odds`: Außenseiter, `race_risk`, Temp-Mods).
3. **Schicht 3 — Simulation:** `RaceSimulator` Tick-Schritte, Events, Varianz — Ergebnis kann von `win_p` abweichen (Spannung), aber nicht beliebig (Korrelation halten).
4. **Schicht 4 — Payout:** `main.gd` — `ceil(stake * odds)` + Extras.
5. **Schicht 5 — Run-Pacing:** Budget, Druck, Shop, Nodes.

Abgleich: Korrelation **Quote ↔ Outcome** regelmäßig loggen (siehe `balance_debug_telemetry.md`).

## 6. Wichtigste Zielmetriken (Kurz)

- Favoriten-Quote vs. tatsächliche Sieghäufigkeit (Kalibrierung).
- ROI je Wettart (Win / Place / Extra).
- Verteilung Endbudget nach Rennen 1/2/3.
- Pickraten Traits/Relikte (kein „immer picken“ &gt; 65 % bei gleicher Seltenheit).

## 7. Reihenfolge der Balancing-Arbeit

1. **Ökonomie & Payouts stabilisieren** (Place-ROI, ggf. Startbudget) — sonst sind alle anderen Messungen verzerrt.
2. **Quoten vs. Outcome** (Favoriten-/Außenseiter-Korridor) — `BASE_NOISE`, `overround`, ggf. `outsider`-Mult.
3. **Rennsimulation** — `race_variance_scale`, Event-Chance, keine dominanten Track-Stacks.
4. **Traits & Relikte** — Synergien (`_synergy_bonus`), Soft-Caps.
5. **Events & Nodes** — Risiko vs. Belohnung, Druck-Ökonomie.
6. **Meta & Content** — nach stabiler Run-Schicht.

## 8. Annahmen

- Drei Rennen pro Run (`RunState.RACES_PER_RUN`) bleiben Referenz für Pacing-Ziele.
- Spieler wählen Assel, setzt Win/Place/Extra — keine vollständige Buchmacher-Simulation.
- „Gute Spieler“ im Metrik-Sinn: verstehen Fit-Tiers, streuen Einsätze, nutzen Erklärungstexte.

## Verwandte Dokumente

- `race_balance_model.md` — Faktoren & Gewichte
- `odds_and_payout_model.md` — Quoten & Auszahlung
- `risk_reward_model.md` — Wetten, Nodes, Druck
- `run_pacing_balance.md` — Budget & Eskalation
- `fairness_and_rng.md` — RNG-Schichten
- `dominant_strategy_risks.md` — Anti-Patterns
- `balance_playtest_plan.md` / `balance_playtest_questions.md`
