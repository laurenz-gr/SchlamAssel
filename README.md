# SchlamAssel

Roguelike-Rennstall mit Kellerasseln (Design + MVP-Simulation). Siehe [Core GDD](docs/superpowers/specs/2026-04-05-schlamassel-core-design.md) und [Implementierungsplan](docs/superpowers/plans/2026-04-05-schlamassel-mvp-implementation.md).

## Voraussetzungen

- Node.js 20+

## Installation

```bash
npm install
```

## Spielen (aktuell: Terminal-Demo)

Ein vollständiges Rennen mit Log, Quoten, fest eingebauten Beispiel-Wetten und Post-Mortem:

```bash
npm run demo
```

Anderes Ergebnis (deterministischer Seed):

```bash
SEED=123 npm run demo
```

**Hinweis:** Es gibt noch keine interaktive Eingabe – Wetten und Asseln sind im Demo-Skript fest verdrahtet. Nächster Schritt wäre z. B. readline/prompt oder eine Web-UI.

## Tests

```bash
npm test
```
