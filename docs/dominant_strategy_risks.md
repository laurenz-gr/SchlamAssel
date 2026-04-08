# Dominante Strategien — Risiken & Frühwarnungen

Ziel: **keine** dauerhaft optimale Ein-Button-Strategie in Wetten, Builds oder Strecken.

## 1. Aktiv gesuchte Anti-Patterns

| Pattern | Symptom | Hebel |
|---------|---------|--------|
| **Immer Trait X** | Pickrate &gt; 65 % bei gleicher Seltenheit | Trait-Werte, Kosten, Strecken-Mix |
| **Immer Place** | Place-ROI &gt; 1.1 dauerhaft | Place-Formel, Auszahlung, Overround |
| **Nie wetten** | Wett-UI irrelevant | Mindest-Payouts, Tutorial, Odds-Anreiz |
| **Immer wetten** | Budget ohne Skill-Expression | Druck, Bad-Runs, Stake-Caps |
| **Feuchte-Only-Build** | Winrate stark korreliert mit `humidity` | Climate-Streak-Mix, Soft-Cap |
| **Bookmaker + Outsider** | Budget-Explosion ab Rennen 2–3 | Stack-Cap, diminishing returns |
| **Ein Relikt schlägt alle** | Pickrate &gt; 70 % bei Verfügbarkeit | Relikt-Power, Nebenkosten, Konter-Strecken |

## 2. Wettarten

- **Win-only-Metas:** Wenn Win-EV systematisch &gt; Place → ok für aggressive Spieler; wenn **immer** für alle Builds → Place-Quote oder Sieg-Sim anpassen.
- **Außenseiter-Extra:** Wenn Underdog-Wette + Relikt **automatisch** bestes EV → Druck-Kosten erhöhen oder Quote deckeln.

## 3. Track-Affinität

- **Skalierung:** `surface_affinity_*` und `moisture_fit` dürfen nicht mit **gleichtypischen** Strecken in jedem Run stacken ohne Gegenstrecken (Klimaserie ist bereits ein Hebel — `climate_streak` in `RunState`).

## 4. Events

- **Event-System bevorzugt Setup Y:** Wenn `heat`/`gravel`/`pack` immer dieselben Traits trifft, wird Meta stale — Gewichte und `event_chance` pro Track rotieren.

## 5. Monitoring (laufend)

- Telemetrie: `bet.win`, `bet.place`, `bet.top2`, … Nutzung
- Build-Tags: Trait-Kombinationen, Relikt-Liste
- Outcome: Siegquote pro Favoriten-Bucket

Details: `data/balance_risks_manifest.json`.

## 6. Abgrenzung

**Situative Dominanz** (auf dieser Strecke ist Build A klar best) ist **erwünscht** — nur **Run-übergreifende** Dominanz ist das Problem.
