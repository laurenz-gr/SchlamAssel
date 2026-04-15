# SchlamAssel

Roguelike-Rennstall mit Kellerasseln (Design + MVP-Simulation).  
Siehe [Core GDD](docs/superpowers/specs/2026-04-05-schlamassel-core-design.md) und [Implementierungsplan](docs/superpowers/plans/2026-04-05-schlamassel-mvp-implementation.md).

## Projektstände

- `godot/`: aktueller Godot-4.x-Vertical-Slice (UI + Rennen + Wetten + Shop + 3-Rennen-Run).
- `src/` + `tests/`: erste TypeScript-Implementierung (CLI-Simulation), weiterhin nützlich als Referenz für Balancing, Tests und Sim-Logik.

## Godot-Vertical-Slice starten

1. Godot 4.6+ öffnen.
2. Projektordner `godot/` importieren.
3. Startszene ist `res://scenes/meta/title_screen.tscn`.

Details: `godot/README.md`

Schneller Godot-Check aus dem Repo-Root (Spiel-Logik-Harness + UI-Smoke/E2E):

```bash
./scripts/test-godot.sh
```

Balancing-Probe aus dem Repo-Root:

```bash
./scripts/probe-godot-balance.sh --runs=120 --seed=20260405
```

## Browserversion (localhost)

Die Browserversion liegt unter `web/` und läuft ohne Build-Schritt.

Option A: erst ins Projektverzeichnis wechseln, dann starten:

```bash
cd /Users/laurenzgruneberg/SchlamAssel
npm run web
```

Option B: von überall starten (ohne `cd`):

```bash
npm --prefix /Users/laurenzgruneberg/SchlamAssel run web
```

Dann im Browser öffnen:

`http://localhost:4173`

Beenden mit `Ctrl+C`.

## TypeScript-CLI (Legacy-Prototyp)

### Voraussetzungen

- Node.js 20+

### Installation

```bash
npm install
```

### Spielen

Interaktiv (eigene Wetten per CLI):

```bash
npm run play
```

Demo-Lauf mit Segment-Log:

```bash
npm run demo
```

Anderer deterministischer Seed:

```bash
SEED=123 npm run demo
```

### Tests

```bash
npm test
```
