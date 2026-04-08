import { describe, it, expect } from "vitest";
import { extraBetHit, extraBetPayout, type ExtraBetSettlementArgs } from "../../src/betting/extraSettlement.js";

const base = (): ExtraBetSettlementArgs => ({
  type: "top2",
  targetIndex: 0,
  order: [2, 0, 1],
  favoriteIndex: 2,
  checkpointLeader: -1,
  midEventCount: 0,
  stake: 10,
  mult: 1.6,
  riskPayoutBonus: false,
});

describe("extraBetHit", () => {
  it("top2 hits when target in first two finishers", () => {
    const a = base();
    a.type = "top2";
    a.targetIndex = 0;
    a.order = [2, 0, 1];
    expect(extraBetHit(a)).toBe(true);
  });

  it("top2 misses when target third", () => {
    const a = base();
    a.type = "top2";
    a.targetIndex = 1;
    a.order = [2, 0, 1];
    expect(extraBetHit(a)).toBe(false);
  });

  it("underdog hits when target wins and is not favorite", () => {
    const a = base();
    a.type = "underdog";
    a.favoriteIndex = 2;
    a.targetIndex = 0;
    a.order = [0, 2, 1];
    expect(extraBetHit(a)).toBe(true);
  });

  it("underdog misses when favorite wins", () => {
    const a = base();
    a.type = "underdog";
    a.favoriteIndex = 2;
    a.targetIndex = 0;
    a.order = [2, 0, 1];
    expect(extraBetHit(a)).toBe(false);
  });

  it("checkpoint hits when leader index matches", () => {
    const a = base();
    a.type = "checkpoint";
    a.checkpointLeader = 1;
    a.targetIndex = 1;
    expect(extraBetHit(a)).toBe(true);
  });

  it("event_trigger hits when enough mid events", () => {
    const a = base();
    a.type = "event_trigger";
    a.midEventCount = 2;
    expect(extraBetHit(a)).toBe(true);
  });
});

describe("extraBetPayout", () => {
  it("pays stake * mult on hit", () => {
    const a = base();
    a.type = "top2";
    a.targetIndex = 0;
    a.order = [0, 2, 1];
    a.stake = 10;
    a.mult = 2;
    expect(extraBetPayout(a)).toBe(20);
  });

  it("adds risk bonus to mult when flagged", () => {
    const a = base();
    a.type = "top2";
    a.targetIndex = 0;
    a.order = [0, 2, 1];
    a.stake = 10;
    a.mult = 2;
    a.riskPayoutBonus = true;
    expect(extraBetPayout(a)).toBe(23);
  });
});
