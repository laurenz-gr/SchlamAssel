# SchlamAssel MVP Vertical Slice – Implementation Plan

> **For Codex:** REQUIRED SUB-SKILL: Use superpowers:executing-plans to implement this plan task-by-task.

**Goal:** Ein **deterministischer, testbarer Kern**: prozedurales Rennen (Segmente + Events aus dem GDD), einfache Quoten, Sieg-/Platz-Wetten, Auszahlung, Post-Mortem-Log – ausführbar per CLI ohne Grafik.

**Architecture:** Reines **Domain-Modul** (TypeScript) mit **injizierbarem Zufall** (`() => number` oder `seedrandom`) für reproduzierbare Tests. Keine Engine in Phase 1: Simulation first, UI später (Vite/React oder Godot – offen). Datenfluss: `BuildTrack` → `planSegments` → `simulateRace` → `settleBets` → `buildPostMortem`.

**Tech Stack:** Node 20+, TypeScript 5.x, **Vitest**, `package.json` mit `"type": "module"`. Optional später: `tsx` für CLI-Dev.

**Normative Spec:** [docs/superpowers/specs/2026-04-05-schlamassel-core-design.md](../specs/2026-04-05-schlamassel-core-design.md) (Abschnitte 4–7, 10.3 Post-Mortem-Idee).

---

## Konventionen

- Alle öffentlichen Funktionen rein funktional wo möglich; **kein** versteckter `Math.random()` in Domain-Code – immer `Rng` übergeben.
- Pfadpräfix: `src/` für Quellcode, `tests/` spiegelt `src/`.
- Commits klein und thematisch (`feat:`, `test:`, `chore:`).

---

### Task 1: Projekt-Scaffold

**Files:**
- Create: `package.json`
- Create: `tsconfig.json`
- Create: `vitest.config.ts`
- Create: `.gitignore` (node_modules, dist, coverage)
- Create: `README.md` (Kurz: `npm i`, `npm test`, Link zum GDD)

**Step 1:** `package.json` mit Scripts `test` → `vitest run`, `test:watch` → `vitest`.

**Step 2:** TypeScript `strict: true`, `moduleResolution: "bundler"` oder `node16`, `outDir: "dist"`.

**Step 3:** Leere `src/index.ts` exportiert Platzhalter.

**Step 4:** Commit

```bash
git add package.json tsconfig.json vitest.config.ts .gitignore README.md src/index.ts
git commit -m "chore: scaffold TypeScript + Vitest for SchlamAssel"
```

---

### Task 2: Domain-Typen (Assel, Strecke, Rennen)

**Files:**
- Create: `src/domain/types.ts`
- Create: `tests/domain/types.test.ts`

**Step 1: Failing test** – prüft, dass ein Beispiel-`RaceParticipant` die erwarteten Felder hat (Compile-/Shape-Test reicht: Export wird importiert).

```typescript
import { describe, it, expect } from "vitest";
import type { RaceParticipant, TrackProfile } from "../../src/domain/types.js";

describe("domain types", () => {
  it("RaceParticipant shape", () => {
    const p: RaceParticipant = {
      id: "a1",
      name: "Test",
      archetype: "Sprinter",
      traits: [],
      stats: { sprint: 5, endurance: 3, grip: 3, nerves: 2, mass: 2, instinct: 3 },
    };
    expect(p.archetype).toBe("Sprinter");
  });

  it("TrackProfile shape", () => {
    const t: TrackProfile = {
      id: "t1",
      length: "mittel",
      humidity: 0.7,
      substrate: "Moos",
      narrowness: 0.4,
      hazardDensity: 0.3,
      tags: ["nass"],
    };
    expect(t.tags).toContain("nass");
  });
});
```

**Step 2:** `vitest run` → erwartet Import-Fehler / fehlende Datei.

**Step 3: Implementation** – in `types.ts`:

- `Archetype` als Union der 8 Archetypen aus GDD 4.1 (gekürzt auf MVP: mindestens `Sprinter`, `Feuchtigkeitsliebhaber`, `Tunnel_Assel`, `Panzer_Assel` – Rest als Union erweiterbar).
- `Stats`-Interface mit `sprint`, `endurance`, `grip`, `nerves`, `mass`, `instinct` (Zahlen 1–10).
- `RaceParticipant`, `TrackProfile` wie oben; `SegmentKind`: `Gerade` | `Kurve` | `Hindernis` | `Gruppe` | `Umwelt` | `Spezial` | `Schluss`.

**Step 4:** `vitest run` → PASS

**Step 5:** Commit `feat(domain): add core types for participant and track`

---

### Task 3: Seeded RNG

**Files:**
- Create: `src/sim/rng.ts`
- Create: `tests/sim/rng.test.ts`

**Step 1: Test**

```typescript
import { describe, it, expect } from "vitest";
import { createRng } from "../../src/sim/rng.js";

describe("createRng", () => {
  it("same seed produces same sequence", () => {
    const a = createRng(42);
    const b = createRng(42);
    expect(a.next()).toBe(b.next());
    expect(a.next()).toBe(b.next());
  });
});
```

**Step 2:** Implementierung: einfacher **mulberry32** oder **xorshift32** in `createRng(seed: number): { next(): number }` mit `next()` in `[0,1)`.

**Step 3:** Tests grün, Commit `feat(sim): seeded RNG for deterministic races`

---

### Task 4: Event-Definitionen (Subset der 12 GDD-Events)

**Files:**
- Create: `src/sim/events.ts`
- Create: `tests/sim/events.test.ts`

**Step 1:** Konstante Liste `EVENTS: RaceEventDef[]` mit mindestens: `feuchte_furche`, `moos_kurve`, `kieselrutsch`, `tunnel_spalt`, `vogelschatten`, `ziellinie_sprint`.  
Jedes `RaceEventDef`: `id`, `segmentKinds`, `telegraphSegments` (0|1|2), `severity: "low"|"mid"|"high"`, `category` (für Cooldown, z. B. `predator` für Vogelschatten).

**Step 2:** Test: jedes Event hat gültige `segmentKinds` und eindeutige `id`.

**Step 3:** Commit `feat(sim): define MVP race event catalog`

---

### Task 5: Event-Auswahl mit Gewichtung und Kategorie-Cooldown

**Files:**
- Create: `src/sim/eventPicker.ts`
- Create: `tests/sim/eventPicker.test.ts`

**Step 1: Test** – gegeben festes `Rng`, `SegmentKind` `Gerade`, Track `humidity` hoch → höhere Chance auf `feuchte_furche` als bei trocken (über viele Ziehungen mit gleichem Seed statistisch oder Snapshot eines einzelnen Aufrufs mit gemocktem Rng).

Einfacherer Test: **deterministisch** `Rng` mit fester Sequenz; assert welches Event gewählt wird.

**Step 2:** Funktion `pickEvent(args): RaceEventDef` mit:

- Filter Events nach `segmentKinds` match.
- Gewicht = `baseWeight * humidityMod * archetypeMod` (Start: `baseWeight=1`, Mods in Tabelle hardcodiert für MVP).
- Wenn letztes Event `category === "predator"`, filtere `predator` für **nächstes** Segment aus (GDD 6.2 Anti-Spam).

**Step 3:** Tests, Commit `feat(sim): weighted event pick with predator cooldown`

---

### Task 6: Race-State und Segment-Auflösung

**Files:**
- Create: `src/sim/raceState.ts`
- Create: `tests/sim/raceState.test.ts`

**Step 1:** Interface `RaceState`: `positions: Record<participantId, number>`, `pace: Record<...>`, `segmentIndex`, `log: RaceLogEntry[]`, `rollCount` (für Props), `humidityEffective`.

**Step 2:** Funktion `applyEventOutcome(state, event, participants, rng): RaceState` – MVP-Logik als **einfache Tabellen**:

- z. B. `kieselrutsch`: `grip + mass` vs. Schwellwert → `positionDelta` -1 oder 0.
- `tunnel_spalt`: wenn Archetyp `Tunnel_Assel` → +2 Positionen, sonst 0.
- `vogelschatten`: `instinct` check, bei Fail -3 (nie Run-Ende; nur Positionsänderung).

**Step 3:** Test: ein Teilnehmer mit hohem `grip` überlebt `kieselrutsch` öfter als einer mit niedrigem (mit gleichem Rng Seed und zwei States vergleichen oder Monte-Carlo mit festem Seed).

**Step 4:** Commit `feat(sim): apply event outcomes to race state`

---

### Task 7: Vollständige Renn-Simulation `simulateRace`

**Files:**
- Create: `src/sim/simulateRace.ts`
- Create: `tests/sim/simulateRace.test.ts`

**Step 1:** Funktion `buildSegmentPlan(track, rng): SegmentKind[]` – Länge abhängig von `track.length` (`kurz`=6, `mittel`=9, `lang`=12).

**Step 2:** `simulateRace({ track, participants, seed }): { finalOrder: string[]; log; postMortemFactors }`

- Schleife Segmente: Telegraph-Queue für high-severity (optional vereinfacht: high events nur ab Segment ≥ 2).
- Nach letztem Segment: `finalOrder` nach Position.

**Step 3:** Test: gleicher `seed` → gleiche `finalOrder`; unterschiedlicher `seed` → kann abweichen.

**Step 4:** Commit `feat(sim): end-to-end segment loop and final order`

---

### Task 8: Quoten (v1) und angezeigte Quote

**Files:**
- Create: `src/betting/odds.ts`
- Create: `tests/betting/odds.test.ts`

**Step 1:** `estimateWinProbabilities(participants, track): Record<id, number>` – MVP: **heuristisch** aus Summe `sprint+endurance+grip` plus Archetyp-Bonus wenn Track-Tag passt (z. B. `Feuchtigkeitsliebhaber` + `humidity>0.6`).

**Step 2:** Normalisieren auf Summe 1.

**Step 3:** `displayOdds(prob, spread = 0.05): number` – z. B. `1 / (prob + spread)` gekappt.

**Step 4:** Test: Wahrscheinlichkeiten summieren sich zu ~1; Favorit hat höhere Siegwahrscheinlichkeit bei klarem Stat-Vorteil.

**Step 5:** Commit `feat(betting): heuristic win probs and displayed odds`

---

### Task 9: Wetten platzieren und abrechnen

**Files:**
- Create: `src/betting/settlement.ts`
- Create: `tests/betting/settlement.test.ts`

**Step 1:** Typen `BetKind: "win" | "place"`; `Bet: { kind; participantId; stake; oddsAtPlacement }`.

**Step 2:** `settleBets(bets, finalOrder): { payouts: number; results: BetResult[] }`  
- `win`: nur Platz 1.  
- `place`: Top 3 bei `participants.length >= 5`, sonst Top 2 (konfigurierbare Konstante im Modul).

**Step 3:** Test: bekannte `finalOrder`, erwartete Auszahlung `stake * odds` bei Gewinn, 0 bei Verlust.

**Step 4:** Commit `feat(betting): win and place settlement`

---

### Task 10: Post-Mortem (lehrreich, GDD 10.x)

**Files:**
- Create: `src/meta/postMortem.ts`
- Create: `tests/meta/postMortem.test.ts`

**Step 1:** `buildPostMortem({ track, participant, log, finalOrder }): string[]` – 2–3 Zeilen: z. B. „Feuchtigkeit hoch – dein Trocken-Typ hatte keinen Bonus“, „Vogelschatten Segment 5: Instinkt zu niedrig“.

**Step 2:** Test: festes Szenario liefert erwartete Substrings.

**Step 3:** Commit `feat(meta): post-mortem lines from race log`

---

### Task 11: CLI-Demo (`npm run demo`)

**Files:**
- Create: `src/cli/demoRace.ts`
- Modify: `package.json` (script `demo`)

**Step 1:** Script lädt 4 hardcodierte `RaceParticipant`, eine `TrackProfile`, ruft `simulateRace`, druckt JSON oder lesbare Zeilen (FinalOrder, Log-Kurzform, eine Beispiel-Wette mit Settlement).

**Step 2:** Ausführung mit `npx tsx src/cli/demoRace.ts` oder kompiliertes `node dist/cli/demoRace.js` – im README dokumentieren.

**Step 3:** Kein Pflicht-Test für CLI (optional Smoke-Skript); Commit `feat(cli): demo race and sample bet`

---

### Task 12: Playtest- / Qualitäts-Checkliste (manuell)

**Files:**
- Modify: `README.md`

**Step 1:** Abschnitt „MVP-Checks“: (1) gleicher Seed → gleiches Ergebnis, (2) Assel mit passendem Archetyp gewinnt öfter auf passender Strecke (manuell mehrere Seeds), (3) Post-Mortem erwähnt mindestens ein dominantes Event.

**Step 2:** Commit `docs: add MVP manual playtest checklist`

---

## Explizit später (nicht in diesem Plan)

- Props-Wetten („2× eingerollt“) nachdem `rollCount` und Panzer-Aktionen im Log verlässlich sind.
- In-Race-Player-Aktionen (Spray, Einrollen-Button) – eigener Plan mit `PlayerAction` Queue.
- Stall-Shop, Ressourcen Geld/Feuchtigkeit/Stress – Ökonomie-Plan Task 13+.
- Grafik/UI (Godot oder Web).

---

## Reihenfolge-Pflicht

Tasks **1 → 12** strikt nacheinander; jeweils Tests grün vor Commit.

---

## Nach dem Plan

Plan gespeichert unter `docs/superpowers/plans/2026-04-05-schlamassel-mvp-implementation.md`.

**Zwei Umsetzungsoptionen:**

1. **Subagent-Driven (diese Session)** – Frischer Subagent pro Task, Review zwischen Tasks, schnelle Iteration (@superpowers:subagent-driven-development).

2. **Parallele Session** – Neue Session mit @superpowers:executing-plans, Batch mit Checkpoints.

Welche Option möchtest du?
