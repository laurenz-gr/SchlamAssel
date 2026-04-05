# SchlamAssel

Roguelike-Rennstall mit Kellerasseln (Design + MVP-Simulation). Siehe [Core GDD](docs/superpowers/specs/2026-04-05-schlamassel-core-design.md) und [Implementierungsplan](docs/superpowers/plans/2026-04-05-schlamassel-mvp-implementation.md).

## Voraussetzungen

- Node.js 20+

## Installation

```bash
npm install
```

## Spielen

### Interaktiv (eigene Wetten, readline)

Ein Rennen mit Eingabe von Seed, WIN- und optionaler PLACE-Wette über die Tastatur:

```bash
npm run play
```

### Demo (fest verdrahtet)

Vollständiges Rennen mit ausführlicherem Segment-Log, Quoten und fest eingebauten Beispiel-Wetten plus Post-Mortem:

```bash
npm run demo
```

Anderes Ergebnis (deterministischer Seed, nur Demo):

```bash
SEED=123 npm run demo
```

## Tests

```bash
npm test
```
