import { describe, expect, test } from "vitest";
import { syncBetPicksAfterRosterChange } from "../src/state/betSync";

describe("betSync", () => {
  test("zieht Win- und Platz-Tipp mit, wenn sie auf der alten aktiven Assel lagen", () => {
    const bets = { winIdx: 1, placeIdx: 1, winStake: 2, placeStake: 1 };
    syncBetPicksAfterRosterChange(bets, 1, 3);
    expect(bets.winIdx).toBe(3);
    expect(bets.placeIdx).toBe(3);
  });

  test("lässt fremde Tipps unverändert", () => {
    const bets = { winIdx: 2, placeIdx: 4, winStake: 1, placeStake: 1 };
    syncBetPicksAfterRosterChange(bets, 1, 3);
    expect(bets.winIdx).toBe(2);
    expect(bets.placeIdx).toBe(4);
  });
});
