import { describe, it, expect } from "vitest";
import { ASSELS, TRACKS } from "../src/data";
import { neutralMods } from "../src/domain/types";
import { Rng } from "../src/engine/rng";
import { buildMods, createRun, setActiveAssel, trainingFor } from "../src/state/runState";
import { applyStableChoice } from "../src/state/stableTraining";
import {
  winProbabilities,
  placeProbabilitiesFromWin,
  decimalOddsFromProb,
  integerPayout,
  computeBettingOdds
} from "../src/engine/odds";

const sum = (xs: number[]) => xs.reduce((a, b) => a + b, 0);

describe("odds", () => {
  it("winProbabilities normalisieren auf 1", () => {
    const probs = winProbabilities(ASSELS, TRACKS[0], neutralMods(0, 0), new Rng(123));
    expect(probs.length).toBe(ASSELS.length);
    expect(sum(probs)).toBeCloseTo(1, 6);
    expect(probs.every((p) => p > 0)).toBe(true);
  });

  it("placeProbabilities normalisieren auf 1", () => {
    const win = winProbabilities(ASSELS, TRACKS[0], neutralMods(0, 0), new Rng(7));
    const place = placeProbabilitiesFromWin(win);
    expect(sum(place)).toBeCloseTo(1, 6);
  });

  it("decimalOddsFromProb fällt mit steigender Wahrscheinlichkeit", () => {
    expect(decimalOddsFromProb(0.1, false)).toBeGreaterThan(decimalOddsFromProb(0.5, false));
    expect(decimalOddsFromProb(0.5, false)).toBeGreaterThanOrEqual(1.1);
  });

  it("integerPayout rundet ab (Floor)", () => {
    expect(integerPayout(2, 1.85)).toBe(3);
    expect(integerPayout(1, 1.1)).toBe(1);
    expect(integerPayout(0, 5)).toBe(0);
  });

  it("computeBettingOdds liefert konsistente Arrays + Favorit", () => {
    const odds = computeBettingOdds(ASSELS, TRACKS[0], neutralMods(0, 0), new Rng(42));
    expect(odds.winOdds.length).toBe(ASSELS.length);
    expect(odds.placeOdds.length).toBe(ASSELS.length);
    const maxProb = Math.max(...odds.winProbs);
    expect(odds.winProbs[odds.favoriteIdx]).toBe(maxProb);
  });

  it("Training wirkt nur auf die aktive Assel in den Quoten", () => {
    const run = createRun([0, 1], 0, 77);
    applyStableChoice(trainingFor(run, 0), "sprint");
    applyStableChoice(trainingFor(run, 0), "sprint");

    const oddsTrainedActive = computeBettingOdds(ASSELS, TRACKS[0], buildMods(run), new Rng(42));
    setActiveAssel(run, 1);
    const oddsOtherActive = computeBettingOdds(ASSELS, TRACKS[0], buildMods(run), new Rng(42));

    expect(oddsTrainedActive.winProbs[0]).not.toBe(oddsOtherActive.winProbs[0]);
    expect(oddsTrainedActive.winProbs[0]).toBeGreaterThan(oddsOtherActive.winProbs[0]);
  });
});
