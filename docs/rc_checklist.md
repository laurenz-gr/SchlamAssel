# Release-Kandidat-Checkliste (Run-Depth / Balancing)

Vor RC: strukturierte Pass/Fail-Notizen pro Batch. Zielkorridore siehe `docs/balancing_risks.md` und `data/balance_targets_manifest.json` (falls vorhanden).

## Telemetrie (pro Testbatch)

| Kriterium | Ziel / Notiz | Pass |
|-----------|----------------|------|
| Favorite-Winrate | Kein extremer Outlier über viele Rennen; siehe `TelemetryLogger.brief_summary()` (FavWin) | |
| Place-ROI | Nicht dauerhaft > 1.5 oder < 0.6 ohne erklärbaren Grund | |
| Spezialwetten | `XBetHit` und Stake/Payout aus `user://telemetry_runs.jsonl` | |
| Renn-Typen | Verteilung `standard` / `elite` / `boss` / `blackout` aus Snapshot `race_kind_counts` | |

## Dominant Strategy (manuell + Logs)

| Build / Wette | Beobachtung | Pass |
|---------------|-------------|------|
| Nur Favoriten-Sieg | Zu stark? | |
| Nur Underdog-Spezial | Zu stark? | |
| Feuchte-Build + Wet-Serie | Synergie OK? | |

## Must-have-Flow

- [ ] Run mit DE und EN ohne sichtbare Missing-Keys (siehe `godot/tests/regression/test_reg_missing_l10n_keys.gd`)
- [ ] Audio/VFX: `godot --path godot --headless -s res://scripts/dev/smoke_audio_vfx_manifest.gd` (Exit 0)
- [ ] GUT: relevante Suites grün
- [ ] `npm test` (TS) grün

## Sign-off

- Datum:
- Build / Commit:
- Ergebnis: RC ja / nein
