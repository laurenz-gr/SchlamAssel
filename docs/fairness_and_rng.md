# Fairness & kontrollierter RNG

## 1. RNG-Schichten

| Schicht | Quelle | Spieler-Erwartung |
|---------|--------|-------------------|
| **Run-Seed / Master-Seed** | `GameState` + `race_seed` | Reproduzierbarkeit für Debug und Tests |
| **Quoten-Rauschen** | `OddsCalculator` pro `win_probabilities`-Aufruf | „Markt wackelt“ — kurz vor Rennen stabil halten (einmal pro Wettphase) |
| **Tick-Rauschen** | `RaceSimulator` pro Tick (`randf_range`, Events) | Dynamisches Rennen; kein deterministischer Sieg aus Quote allein |
| **Event-Auswahl** | `run_event_system` / Simulator | Lesbare Ereignisse mit erklärbaren Effekten |

**Policy:** Keine **zwei** unabhängige „alles-oder-nichts“-Würfel ohne dazwischenliegende Entscheidung (z. B. nicht gleichzeitig extrem hohe Tick-Varianz und extrem hohe Quoten-Noise).

## 2. Was vollständig zufällig sein darf

- Kosmetische Variation, welches **Ereignis** aus dem Pool zieht (bei fairer Verteilung).
- Feine Positionswechsel im Mittelfeld **nach** dem ersten Drittel.

## 3. Was nur in engen Grenzen variieren soll

- **Siegwahrscheinlichkeit** nach Stats/Fit: Rauschen skaliert mit `BASE_NOISE`, Hazards, `event_chance` — nicht unbegrenzt.
- **Nachwirkungen** (`event_*_mod`): hart geclamped in `apply_race_aftereffects`.

## 4. Frühe Frustspitzen vermeiden

- Rennen 1: `race_variance_scale` niedriger als später — weniger „random loss“.
- Keine unfairen **Sonderregeln** im ersten Rennen ohne Vorwarnung (Slice-Policy).
- Tutorial / Copy: Fit-Tier und Varianz-Label (`presentation_variance_risk_key`) erklären Erwartung.

## 5. Negative Ketten

- Wenn 2–3 harte Events hintereinander: **Druck** steigt, aber Recovery-Optionen (Shop, stabile Node) sichtbar halten.
- Meta: TW-Minimum bei Teilnahme (`meta_progression_economy.md`).

## 6. Boss / Elite / Sonderrennen

- **Distanz:** In einem 3-Rennen-Run: höchste Intensität typischerweise **Rennen 3** oder explizit gewählter Elite-Node.
- **Regeln:** Max. **eine** Primärregel pro Sonderrennen (siehe `balancing_risks.md`) — mehrere harte Regeln gleichzeitig = unfair wahrgenommen.

## 7. Rubber-Banding

Minimal — siehe `race_balance_model.md`. Fairness kommt aus **klaren Ursachen** (Fit, Event, Wettentscheidung), nicht aus Künstlicher Platzierung.

## 8. Playtest-Fragen

Siehe `balance_playtest_questions.md` — insbesondere „Wirkt Niederlage lernbar?“
