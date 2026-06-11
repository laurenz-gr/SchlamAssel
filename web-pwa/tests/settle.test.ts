import { describe, it, expect } from "vitest";
import { settle } from "../src/state/settle";
import type { BettingOdds } from "../src/engine/odds";
import type { BetSelection } from "../src/ui/router";

const odds: BettingOdds = {
  winProbs: [0.4, 0.3, 0.3],
  placeProbs: [0.5, 0.3, 0.2],
  winOdds: [2.0, 3.0, 4.0],
  placeOdds: [1.3, 1.6, 2.0],
  favoriteIdx: 0
};

describe("settle", () => {
  it("zahlt Siegwette bei Sieg aus", () => {
    const bets: BetSelection = { winIdx: 0, winStake: 2, placeIdx: null, placeStake: 0 };
    const s = settle([0, 1, 2], odds, bets);
    expect(s.winHit).toBe(true);
    expect(s.winPayout).toBe(4); // floor(2 * 2.0)
    expect(s.net).toBe(2);
  });

  it("verliert Siegwette bei Niederlage", () => {
    const bets: BetSelection = { winIdx: 1, winStake: 3, placeIdx: null, placeStake: 0 };
    const s = settle([0, 1, 2], odds, bets);
    expect(s.winHit).toBe(false);
    expect(s.net).toBe(-3);
  });

  it("zahlt Platzwette bei Top-3", () => {
    const bets: BetSelection = { winIdx: 0, winStake: 0, placeIdx: 2, placeStake: 2 };
    const s = settle([1, 2, 0, 3, 4, 5], odds, bets);
    expect(s.placeHit).toBe(true);
    expect(s.placePayout).toBe(4); // floor(2 * 2.0)
  });

  it("zahlt Platzwette nicht außerhalb der Plätze", () => {
    const bets: BetSelection = { winIdx: 0, winStake: 0, placeIdx: 2, placeStake: 2 };
    const s = settle([1, 0, 3, 2, 4, 5], odds, bets);
    expect(s.placeHit).toBe(false);
    expect(s.net).toBe(-2);
  });
});
