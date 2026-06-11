import { describe, expect, test } from "vitest";
import { createRun, raceOffersForRun, selectRaceOffer } from "../src/state/runState";

describe("runState race offers", () => {
  test("selects an offer as the current race track and applies its bonus", () => {
    const run = createRun(0, 1234);
    const offer = raceOffersForRun(run).find((candidate) => candidate.budgetBonus > 0);

    expect(offer).toBeDefined();
    selectRaceOffer(run, offer!);

    expect(run.trackIds[run.raceIndex]).toBe(offer!.trackId);
    expect(run.budget).toBe(12 + offer!.budgetBonus);
  });
});
