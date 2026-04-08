# Quoten- und Auszahlungsmodell

Spielerfreundliches Modell: **keine vollständige Wettmarkt-Simulation**, sondern nachvollziehbare Bruchteile („faire“ Basis + Buchmacher-Overround + Run-Mods).

## 1. Siegchance (`win_probabilities`)

1. Für jede Assel: `score = base_performance(...)` (siehe `race_balance_model.md`).
2. Softmax: `raw_i = exp(score_i)`, `p_i = raw_i / sum(raw)`.

**Lesbarkeit:** `presentation_win_chance_bucket_key` gruppiert für UI (Favorit / Anwärter / Außenseiter / Longshot).

**Policy:** `p` darf nicht beliebig von der wahrgenommenen Stärke abweichen — bei großer Diskrepanz zwischen Tooltip und Ergebnis häufen sich „RNG-Beschwerden“.

---

## 2. Platzwahrscheinlichkeit (`place_probabilities_from_win`)

Abgeleitet aus Siegvektor: Boost pro Konkurrent über Kreuz, dann Normalisierung und Clamp pro Slot.

**Zweck:** Platz-Quote soll **glatter** sein als Sieg — geeignet für „sichere“ Teiltreffer.

**Balance-Risiko:** Kann **EV zu hoch** machen wenn Auszahlung großzügig — laut Probe zu prüfen (`balancing_notes.md`).

---

## 3. Dezimalquoten (`decimal_odds_from_prob`)

```
o = 1 / (p * overround)
overround = 1.08
optional: bookmaker_relic → o *= 1.08
min o: 1.1, gerundet auf 0.1
```

**Bedeutung:** Niedriges `p` → hohe Quote; Overround senkt Auszahlung leicht zugunsten Hausvorteil (spürbar, aber nicht extrem).

---

## 4. Zusätzliche Multiplikatoren (`main.gd` — `_recompute_odds`)

Pro Assel `i`:

- **Außenseiter-Bonus:** wenn `p < 0.2` → Faktor `1 + outsider_odds_bonus` (Standard 0 außer Upgrades).
- **Race-Risk:** `1 + current_race_index * 0.04` (spätere Rennen: höhere Quoten / mehr Spread).
- **Temp:** `race_temp_win_odds_mult`, `race_temp_place_odds_mult`.

**Design-Intent:** Spätere Rennen fühlen sich „größer“ an; Außenseiter bleiben attraktiv; Relikte/Events können kurzzeitig shiften.

---

## 5. Auszahlungslogik (`OddsCalculator.integer_payout_from_decimal_odds` — nach Rennen)

- **Sieg:** wenn getippter Index gewinnt: `floor(win_stake * cached_win_odds)` (stake bereits abgezogen; siehe Kommentar in `odds_calculator.gd` zu kleinen Stakes).
- **Platz:** wenn Platzregel erfüllt: `floor(place_stake * cached_place_odds)`.
- **Extra-Wetten:** Dictionary `extra_bets` mit Typ, Stake, Multiplikator — siehe `_resolve_extra_bet_result`.
- **Event-Bonus:** `race_temp_reward_bonus` additiv zum Payout.

**Wichtig:** `cached_*` stammt vom **Wettzeitpunkt** — konsistent mit Info-Asymmetrie-Regel (kein Nachträgliches Ändern der Quote nach Insider-Wissen im Slice).

---

## 6. Wettarten & Entscheidungsdesign

| Wettart | Risiko | Rolle im Modell |
|---------|--------|-----------------|
| **Win** | Hoch | Haupt-Risk/Reward; soll nicht immer EV-Best sein |
| **Place** | Mittel | Stabilisierung; darf nicht Dauer-Autowin (ROI!) |
| **Extra** (Top2, Underdog, Checkpoint, Trigger-Event) | Variabel | Opt-in-Spikes; Druck/Pressure bei riskanten Typen |

**Anti-Pattern:** „Immer nur Place“ oder „Immer nur Außenseiter-Extra“ dominiert → Hebel an Stake-Caps, Odds-Floor, EV.

---

## 7. Sonderwetten (optional / später)

Wenn erweitert: eigene **implizite p** aus derselben Sim-Schicht ableiten oder konservative Haus-Tabelle — vermeiden, dass Sonderwetten **systematisch** besser sind als Win/Place ohne höheres Risiko.

---

## 8. Zielkorridore

Siehe `data/odds_balance_manifest.json`:

- Favoriten-Quote vs. Siegrate
- Place-ROI-Band
- Maximaler Spread zwischen bester und schlechtester Siegquote im Feld

---

## Verwandte Dokumente

- `risk_reward_model.md` — Druck, Nodes, Verlusttoleranz
- `fairness_and_rng.md` — wo RNG die Quote berührt
