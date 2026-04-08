# Balancing Notes - Vertical Slice

## Zielmetriken (Slice)
- Sessiondauer: 3 bis 5 Minuten
- Erwartete Run-Winrate (erste Version): 35 bis 55 Prozent
- Rennen-Lesezeit: kurz und klar, kein Leerlauf

## Aktuelle Balancing-Hebel
- **Budget:** `RunState.START_BUDGET`
- **Odds-Varianz:** `OddsCalculator.BASE_NOISE`
- **Renn-Varianz pro Rennen:** `RunState.race_variance_scale()`
- **Event-Häufigkeit:** `TrackData.event_chance`
- **Auszahlungsformel:** Result-Berechnung in `main.gd`

## Erste Beobachtungen
- Kombination aus Sieger- und Platzwette reduziert Frust und hält Runs stabil.
- Rennen 3 (Lampenbahn) liefert den gewünschten "Boss-Rennen"-Charakter durch höhere Härte.
- Post-Mortem hilft, Niederlagen als lernbar statt zufällig wahrzunehmen.

## Nächste Balancing-Tests
- 60 bis 120 Auto-Runs mit `run_balance_probe.sh` fahren.
- Favoriten-Winrate und Place-ROI gegen Zielkorridor prüfen.
- Event-Gewichte für Wiederholungsgefühl kalibrieren (insb. `heat` vs `gravel`).
- Upgrade-Angebote auf wahrnehmbaren, aber nicht dominanten Impact prüfen.

## Gemessene Probe-Ergebnisse nach Place-Tuning (2026-04-06)

- **Fix:** `OddsCalculator.integer_payout_from_decimal_odds` (Floor statt Ceil) + `place_decimal_odds_from_prob` mit `PLACE_EXTRA_OVERROUND` (aktuell **2.2**).
- **Probe:** `--runs=120`, Seeds 20260405 / 20260406 / 20260407 / 42 — **Place ROI** jeweils ca. **1.0–1.08** (Zielkorridor aus Balancing-Strategie).
- **Hinweis:** Ceil bei Stake 1 und Quote ~1.1 hatte effektiv **2.0** Dezimalquote erzeugt und den Place-ROI künstlich nach oben gezogen.

## Run-Ökonomie (2026-04-06)

- **`RunState.START_BUDGET` / `GameState.BASELINE_BUDGET`:** **18** (vorher 25), HUD-Risiko-Schwellen in `main.gd` an Startbudget angepasst (knapp ≤6 / mittel ≤12).
- **`balance_probe`:** Stakes wie UI-Default **5+3** (vorher 2+1); sonst unrealistisch milde Probe. Beispiel `--runs=400 --seed=20260406`: **Runs gewonnen 369/400** (~7,8 % Verlustquote), Place ROI ~**1,30** (anderes Stake-Muster — separat bei Bedarf nachkalibrieren).

## Gemessene Probe-Ergebnisse (2026-04-06)
- **Probe A:** `--runs=120 --seed=20260405`
  - Runs gewonnen: **120/120** (100.0%)
  - Favoriten-Winrate: **21.39%**
  - Place-ROI: **3.769**
  - Wetten: Favorit **233**, Außenseiter **127**
  - Top-Event-Kombis: `none (62)`, `heat (13)`, `pack (11)`
- **Probe B:** `--runs=120 --seed=20260406`
  - Runs gewonnen: **120/120** (100.0%)
  - Favoriten-Winrate: **20.28%**
  - Place-ROI: **3.589**
  - Wetten: Favorit **241**, Außenseiter **119**
  - Top-Event-Kombis: `none (69)`, `heat (14)`, `pack (10)`

## Interpretation
- Die Slice-Ökonomie ist aktuell **zu großzügig**: Runs gehen praktisch nie verloren.
- Place-Wetten erzeugen mit aktueller Formel einen **zu hohen Erwartungswert**.
- Favoriten gewinnen selten; Feld wirkt breit/randomisiert, was Quotencharakter stärkt, aber Vorhersagbarkeit reduziert.
- Event-Log zeigt häufig `none`, dadurch fühlt sich ein Teil der Rennen weniger unterscheidbar an.

## Priorisierte Tuning-Schritte (nächster Pass)
1. **ROI senken:** Platz-Auszahlung reduzieren (z. B. geringerer Multiplikator oder strengere Platzregel in kleinen Feldern).
2. **Run-Risiko erhöhen:** Startbudget leicht runter oder durchschnittlichen Einsatzdruck erhöhen.
3. **Skill-Expression erhöhen:** Favoriten-Winrate moderat anheben (Track-/Trait-Fit gegenüber Noise stärken).
4. **Event-Varianz verbessern:** `event_chance` in Rennen 2/3 leicht erhöhen, damit weniger `none`-Läufe entstehen.

## Tuning-Backlog
- Quote-Spread zwischen Top-1 und Midfield leicht erhöhen.
- Risiko/Reward für Außenseiterwette auf Rennen 2 feinjustieren.
- Tooltips um konkrete Zahlen (z. B. +0.7 ACC) ergänzen.

## Slice-02 Balancing-Basis (implementiert)
- Quoten berücksichtigen jetzt eine leichte Overround-Logik (`decimal_odds_from_prob`).
- Race-Risiko skaliert stärker mit Rennindex und Event-Kontext.
- Event-Boni/-Kosten greifen direkt in Reward/Budget ein (Pre/Post-Events).
- Mid-Event-Auswahl wurde modularisiert und kann per Unlock erweitert werden (`draft`).

## Neue Checkliste für den nächsten Tuning-Pass
- [ ] Winrate über 120+ Probe-Runs erneut messen (Zielkorridor prüfen).
- [ ] Place-ROI nach Event-Boni validieren.
- [ ] Anteil der Mid-Events pro Rennen prüfen (Rennen 2/3 spürbar variabler).
- [ ] Budget-Snowball durch Post-Event-Boni gegensteuern, falls nötig.
