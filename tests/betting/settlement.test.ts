import { describe, it, expect } from "vitest";
import { settleBets, type Bet } from "../../src/betting/settlement.js";

describe("settleBets", () => {
  it("win bet pays on first place", () => {
    const order = ["x", "y", "z"];
    const bets: Bet[] = [{ kind: "win", participantId: "x", stake: 10, oddsAtPlacement: 3 }];
    const { totalPayout, results } = settleBets(bets, order);
    expect(results[0]!.won).toBe(true);
    expect(totalPayout).toBe(30);
  });

  it("place bet pays top-3 when enough runners", () => {
    const order = ["a", "b", "c", "d", "e"];
    const bets: Bet[] = [{ kind: "place", participantId: "c", stake: 10, oddsAtPlacement: 2 }];
    const { totalPayout } = settleBets(bets, order);
    expect(totalPayout).toBe(20);
  });
});
