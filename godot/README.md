# SchlamAssel Godot Vertical Slice

Godot-4.x-Umsetzung des Assel-Renn-Roguelike-Kerns.

## Start

1. Godot 4.6+ öffnen
2. Ordner `godot/` importieren
3. `res://scenes/meta/title_screen.tscn` starten

## Enthaltene Kernschleife

1. **Pre-Race**: Assel wählen, Strecke/Stats/Traits lesen
2. **Betting**: Sieg- und Platzwette platzieren
3. **Racing**: sichtbare Side-on-Simulation mit Event-Telegrammen
4. **Result**: Platzierung, Auszahlung, kurzes Post-Mortem
5. **Shop**: 1 Upgrade/Relikt wählen
6. **Run-Ende**: nach 3 Rennen (oder Bankrott)

## Struktur

- `scenes/`: modulare UI-, Race- und Meta-Szenen
- `scripts/data/`: `Resource`-Modelle für Asseln, Traits, Tracks, Upgrades
- `scripts/managers/`: Run-Status, Quoten, Simulation, Rewards, Post-Mortem
- `data/`: `.tres`-Inhalte
- **Repo-Root:** Raster-Assets unter `../assets/` und `../assets_vfx/` — im Projektordner per Symlink **`assets` → `../assets`** und **`assets_vfx` → `../assets_vfx`** (damit `res://assets/…` und `res://assets_vfx/…` funktionieren).

## Hinweise

- Globale Zustände laufen nur über die Autoloads `GameState` und `RunState`.
- Der ältere TypeScript-Prototyp im Repo-Root bleibt als mechanische Referenz erhalten.

## Test Harness

Das Projekt enthält einen headless Test-Harness mit Invariant-Checks und einem E2E-Run über drei Rennen:

```bash
godot4 --headless --path "./godot" -s res://scripts/dev/test_harness.gd
```

Der Prozess endet mit Exit-Code `0` bei Erfolg, sonst `1`.

Bequemer Wrapper:

```bash
./godot/scripts/dev/run_harness.sh
```

Headless **UI-Smoke/E2E** (isolierte Panels + **Main-Flow** per Signals: Pre-Race → Tooltip → Wette → Rennen → Ergebnis → Stall → Shop → Rennen 2):

```bash
godot4 --headless --path "./godot" res://scripts/dev/ui_e2e_runner.tscn
./godot/scripts/dev/run_ui_e2e.sh
```

Hinweis: `res://scripts/dev/ui_e2e_test.gd` mit `-s` ist **deprecated** (Autoload-Reihenfolge); immer die Runner-Szene verwenden.

`./scripts/test-godot.sh` im Repo-Root führt Harness und UI-E2E nacheinander aus.

## Balancing-Telemetrie-Probe

Mehrere automatische Runs mit Kennzahlen (Favoriten-Winrate, Place-ROI, Top Event-Kombis):

```bash
./godot/scripts/dev/run_balance_probe.sh --runs=120 --seed=20260405
```
