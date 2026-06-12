import { describe, it, expect } from "vitest";
import { ASSELS, TRACKS, bossTrack } from "../src/data";
import { neutralMods } from "../src/domain/types";
import { simulateToEnd } from "../src/engine/simulate";
import { buildMods, createRun, trainingFor } from "../src/state/runState";
import { applyStableChoice } from "../src/state/stableTraining";

describe("simulate", () => {
  it("ist deterministisch bei gleichem Seed", () => {
    const a = simulateToEnd(ASSELS, TRACKS[0], neutralMods(0, 0), 0, 999);
    const b = simulateToEnd(ASSELS, TRACKS[0], neutralMods(0, 0), 0, 999);
    expect(a.order).toEqual(b.order);
  });

  it("liefert eine vollständige Permutation des Feldes", () => {
    const { order } = simulateToEnd(ASSELS, TRACKS[0], neutralMods(0, 0), 0, 1234);
    expect(order.slice().sort((x, y) => x - y)).toEqual(ASSELS.map((_, i) => i));
  });

  it("verschiedene Seeds erzeugen i. d. R. verschiedene Sieger", () => {
    const winners = new Set<number>();
    for (let s = 1; s <= 30; s++) {
      winners.add(simulateToEnd(ASSELS, TRACKS[0], neutralMods(0, 0), 0, s * 17).order[0]);
    }
    expect(winners.size).toBeGreaterThan(1);
  });

  it("Boss-Strecke läuft ohne Fehler durch", () => {
    const track = bossTrack ?? TRACKS[0];
    const mods = neutralMods(0, 0);
    mods.specialRuleFlags.push("rule_boss_phases");
    const { order } = simulateToEnd(ASSELS, track, mods, 0, 55);
    expect(order.length).toBe(ASSELS.length);
  });

  it("aktive Assel nutzt ihr Training im Rennverlauf", () => {
    const run = createRun([0, 1], 0, 4242);
    const baseline = simulateToEnd(ASSELS, TRACKS[0], buildMods(run), 0, 4242).order;
    const baselineRank = baseline.indexOf(0);

    applyStableChoice(trainingFor(run, 0), "sprint");
    applyStableChoice(trainingFor(run, 0), "sprint");
    applyStableChoice(trainingFor(run, 0), "sprint");
    const trained = simulateToEnd(ASSELS, TRACKS[0], buildMods(run), 0, 4242).order;
    const trainedRank = trained.indexOf(0);

    expect(trainedRank).toBeLessThanOrEqual(baselineRank);
  });
});
