# Balance-Playtest- & Simulationsplan

## 1. Ziele

- Quoten **glaubwürdig** und **spielentscheidend**, nicht nur Dekoration.
- Kein exploit-EV auf Place/Underdog dauerhaft.
- Builds und Strecken **situativ** stark, nicht global dominant.

## 2. Automatisierte Simulation (Batch)

**Tool:** `godot/scripts/dev/balance_probe.gd` + `run_balance_probe.sh` (falls vorhanden).

**Parameter:**

- `--runs=120` Minimum (wie in `balancing_notes.md`)
- Mehrere Seeds für Variabilität (`--seed=…`)

**Metriken pro Batch:**

- Run-Winrate (Slice: Ziel nicht 100 %)
- Favoriten-Siegquote (stärkste `win_p` vs. tatsächlicher Sieger aus Sim)
- Place-ROI (gemittelt)
- Verteilung Wettentscheidungen (Favorit vs. Außenseiter)
- Top-Event-Kombinationen (`event_kinds`)

**Auswertung:**

- Vergleich vor/nach **einem** geänderten Hebel (siehe `balancing_strategy.md`).
- Alarm bei: ROI &gt; 1.15 über Batch; Favoriten-Quote &lt; 20 % bei erwarteter höherer Siegrate.

## 3. Build-Vergleich

Simulierte oder manuelle Runs mit:

- **Low-Fit-Assel** auf feindlicher Strecke
- **High-Fit** + passende Traits
- **Bookmaker-Relikt** an vs. aus
- **Konservativ** (niedrige Stakes) vs. **Aggressiv**

## 4. Quoten vs. Outcome

- Korrelation: Bucket der vorherigen `win_p` (Favorit/…) vs. Platzierung.
- Abweichung ist ok, aber **Trend** soll stimmen (Favoriten nicht immer 4.).

## 5. Nur Playtest beantwortbare Fragen

- Fühlt sich „fast gewonnen“ emotional fair an?
- Sind Quoten **verständlich** ohne Zahlenakrobatik?
- Ist das Rennen **zuschauenswert** bei 2–3 Minuten Session?

Dokumentiert in `balance_playtest_questions.md`.

## 6. Frequenz

- Nach jedem größeren Balance-PR: mindestens ein 120-Run-Batch.
- Vor Release: manuelle Playtests mit Checkliste aus `docs/playtest_checklist.md` + Balance-Fragen.

## 7. Logging (soll implementiert werden)

Siehe `balance_debug_telemetry.md` — Felder für CSV/JSON-Export.
