# Renn-Balancing-Modell

Dieses Dokument beschreibt **welche Faktoren** ein Rennen beeinflussen, wie stark sie wirken dürfen und wie sich **Quoten-Simulation** (`OddsCalculator`) und **Tick-Simulation** (`RaceSimulator`) zueinander verhalten.

## Implementierungsanker

| Bereich | Primärer Code |
|---------|----------------|
| Siegwahrscheinlichkeiten | `godot/scripts/managers/odds_calculator.gd` |
| Tick-Rennen, Events | `godot/scripts/managers/race_simulator.gd` |
| Run-Varianz, Druck | `godot/scripts/managers/run_state.gd` (`race_variance_scale`, `pressure`) |
| Quoten-Mods pro Rennen | `godot/scenes/main/main.gd` (`_recompute_odds`) |

---

## 1. Einflussfaktoren (Schichten)

### 1.1 Basis-Stats der Assel (`AsselData`)

**Kernformel:** `core = 0.35*speed + 0.25*stamina + 0.2*cornering + 0.2*acc`

| Rolle | Stärke im Modell |
|-------|-------------------|
| Primär | Hoch — definiert das „Rating“ der Assel im Feld. |

**Ziel:** Unterschiedliche Asseln bleiben über Runs wiedererkennbar; keine einzelne Stat soll &gt;50 % von `core` erklären (vier Stats teilen sich die Last).

### 1.2 Strecken-Fit (`track_fit_score`)

- **Feuchtigkeit:** `moisture_fit` aus Distanz Assel-Affinität (+ `moisture_fit_bonus`) zur Streckenfeuchte.
- **Oberfläche:** Moos/Rinde/Kies — `surface_affinity_*`.
- **Kurven:** `cornering * 0.12 * turn_count`.
- **Hitze-Stress:** bei `temperature > 0.55`, modifiziert durch `moisture_affinity`.

**Rolle:** Stark bis mittel — Fit ist das Hauptwerkzeug für **situative** Stärke.

**Relikte:** `relic_fog_sprayer` (+0.35*humidity auf Fit), `relic_cork_training` (+0.6 auf Rinde) — können Fit spürbar anheben; gehören zu den **Stack-Risiken** (siehe `dominant_strategy_risks.md`).

### 1.3 Traits (`trait_score_bonus`)

Trait-Werte werden mit Streckenparametern (Feuchte, Surface-Tags, `turn_count`, Karton-Pfad, Hitze) gewichtet.

| Rolle | Erlaubte Wirkung |
|-------|------------------|
| Mittel | Einzeltrait soll selten &gt; ~0.5–0.7 **Score**-Punkte in idealer Kombination liefern (Playtest). |

### 1.4 Training (nur Spieler-Assel)

Additiv auf Stats + Synergy-Anteil in `_synergy_bonus` (skalierte Training-Werte).

| Rolle | Mittel — langsam skalierend über den Run, nicht Sprung in Rennen 1. |

### 1.5 Run-/Event-Mods (`RunState`)

- `event_*_mod` — Nachwirkungen früherer Rennen (geclamped in `apply_race_aftereffects`).
- `race_temp_*` — nur aktuelles Rennen (Speed/Cornering, Quoten-Multis, Reward-Bonus).

| Rolle | Mittel; Clamps verhindern totale Stat-Drift. |

### 1.6 Synergien (`_synergy_bonus`)

Kombinationen Relikt + Trait (z. B. Nebelgerät + Moosläufer), Mid-Race-Sprint + hohe ACC, Außenseiter + Pulkgeist.

| Rolle | Hoch **in der Nische** — explizit überwachen (Pickraten, Winrate nur auf passenden Strecken). |

### 1.7 Rauschen (Quoten-RNG)

`noise_scale = BASE_NOISE + hazards*0.008 + event_chance*0.03`, symmetrisch um 0; `relic_lucky_moss` kann positiv verschieben.

| Rolle | **Leichter bis mittlerer** Einfluss auf `win_p`; darf Favoriten nicht dauerhaft „zerstreuen“. |

### 1.8 Rennsimulation (Tick-Loop)

Unabhängig von `exp(core)` werden Geschwindigkeiten, Stamina, Events, Zufallsstep (`0.92–1.08`) und `variance = race_variance_scale()` angewendet.

| Rolle | Erzeugt **Spannung und Upsets**; darf nicht völlig von Quoten entkoppeln (Telemetrie: Sieger vs. Favoriten-Index). |

---

## 2. Stärkeklassen (Policy)

| Klasse | Beispiele | Max. erwartete Wirkung |
|--------|-----------|-------------------------|
| **Tragend** | Core-Stats, grober Fit | Machen den größten Teil der Differenz aus |
| **Modifikator** | Einzelne Event-Nachwirkungen, kleines Rauschen | Feintuning, keine Build-Definition allein |
| **Situational High-Impact** | Boss-Phasen, Elite-Regeln, starke Relikt+Trait-Synergie | Selten oder opt-in; braucht Telemetrie |

---

## 3. Rubber-Banding

**Standard:** Kein aggressives Rubber-Banding in der Simulation — **kein** erzwungenes Überholen des Leaders.

**Ausnahmen (nur wenn nötig):**

- Spezielle Regeln (`rule_boss_phases`, etc.) ändern **Event-Wahrscheinlichkeit** nach Phase, nicht willkürlich Position.
- **Druck** (`pressure`) erhöht Varianz leicht — eher „mehr Chaos“ als „Künstlicher Sieg“.

Neues hartes Rubber-Banding nur nach Playtest-Beleg und mit eigener Telemetrie-Metrik.

---

## 4. Gefährliche Kombinationen (Watchlist)

 dokumentiert in `data/balance_risks_manifest.json` und `dominant_strategy_risks.md`:

- Feuchte-Stapel: `moisture_feeder`-Artige Traits + `moisture_fit_bonus` + Nebel + nasse Strecken-Serie.
- Quoten-Stapel: `relic_bookmaker_mistake` + `outsider_odds_bonus` + hohe `race_temp_win_odds_mult`.
- Event-Chaos: `rule_elite_risk` + hohe `event_chance` + hoher Druck ohne Recovery.

---

## 5. Abgleich Quoten ↔ Simulation

| Problem | Indikator | Hebel |
|---------|-----------|--------|
| Favorit gewinnt zu selten | Favoriten-Siegquote &lt;&lt; max win_p | `BASE_NOISE` senken, Fit-Gewicht erhöhen, Tick-Varianz leicht senken |
| Außenseiter zu oft | Longshot-Siege &gt; Ziel | Noise/Fit prüfen, ggf. Simulation-Kuppel an Favoriten |
| Quoten „lügen“ | Hohe EV auf schlechten Asseln | Overround, `race_risk` Mult, Bookmaker-Relikt |

---

## 6. Konkrete Konstanten (Stand Code)

Zum schnellen Abgleich bei Tuning (Werte können sich ändern — Manifest ist SSoT für Ziele):

- `OddsCalculator.BASE_NOISE = 0.08`
- `decimal_odds_from_prob`: `overround = 1.08`, `p` clamp 0.025–0.9, Bookmaker +8 % auf Quote
- `race_variance_scale`: Rennen 0 ≈ 0.85, 1 ≈ 1.0, 2+ ≈ 1.2 (+ Druck)
- `main.gd`: `outsider` Mult wenn `p < 0.2`, `race_risk = 1 + race_index * 0.04`

Siehe `data/race_balance_manifest.json` für Zielkorridore.
