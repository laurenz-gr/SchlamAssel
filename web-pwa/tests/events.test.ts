import { describe, expect, test } from "vitest";
import { Rng } from "../src/engine/rng";
import {
  PRE_RACE_EVENTS,
  POST_RACE_EVENTS,
  pickPreRaceEvent,
  pickPostRaceEvent
} from "../src/engine/events";
import {
  createRun,
  buildMods,
  raceVarianceScale,
  pressureLevel,
  addPressure,
  applyRaceAftereffects,
  grantBrokeStipendIfNeeded,
  selectRaceOffer,
  BROKE_STIPEND,
  OFFER_PRESSURE,
  type RunState
} from "../src/state/runState";
import {
  resolvePreRaceEvent,
  resolvePostRaceEvent,
  applyPreRaceEvent,
  applyPostRaceEvent
} from "../src/state/eventFlow";

const PRE_IDS = PRE_RACE_EVENTS.map((e) => e.id);
const POST_IDS = POST_RACE_EVENTS.map((e) => e.id);

describe("event picking", () => {
  test("pre-race pick is deterministic for the same seed", () => {
    const track = null;
    const a = pickPreRaceEvent(track, new Rng(12345), "mixed");
    const b = pickPreRaceEvent(track, new Rng(12345), "mixed");
    expect(a.id).toBe(b.id);
    expect(PRE_IDS).toContain(a.id);
  });

  test("post-race pick always returns a known, non-gated event", () => {
    for (let s = 0; s < 50; s++) {
      const ev = pickPostRaceEvent(null, 1 + (s % 6), new Rng(s * 7 + 1));
      expect(POST_IDS).toContain(ev.id);
    }
  });

  test("last race excludes next-race-only post events", () => {
    for (let s = 0; s < 80; s++) {
      const ev = pickPostRaceEvent(null, 1 + (s % 6), new Rng(s * 13 + 3), true);
      expect(ev.nextRaceOnly).toBeFalsy();
      expect(ev.id).not.toBe("event_illegal_mod_deal");
    }
  });

  test("excluded events are not in the pools", () => {
    expect(PRE_IDS).not.toContain("pre_odds_drift");
    expect(POST_IDS).not.toContain("post_fan_bonus");
    expect(POST_IDS).not.toContain("event_feeder_spill");
  });
});

describe("pressure & variance", () => {
  test("pressure level thresholds match Godot (30/55/80)", () => {
    const run = createRun([0], 0, 1);
    run.pressureValue = 0;
    expect(pressureLevel(run)).toBe(0);
    run.pressureValue = 30;
    expect(pressureLevel(run)).toBe(1);
    run.pressureValue = 55;
    expect(pressureLevel(run)).toBe(2);
    run.pressureValue = 80;
    expect(pressureLevel(run)).toBe(3);
  });

  test("variance scale grows with race index and pressure", () => {
    const run = createRun([0], 0, 1);
    run.raceIndex = 0;
    expect(raceVarianceScale(run)).toBeCloseTo(0.85, 5);
    run.raceIndex = 1;
    expect(raceVarianceScale(run)).toBeCloseTo(1.0, 5);
    run.raceIndex = 2;
    expect(raceVarianceScale(run)).toBeCloseTo(1.2, 5);
    addPressure(run, 80);
    expect(raceVarianceScale(run)).toBeCloseTo(1.2 + 3 * 0.06, 5);
  });

  test("pressure is clamped to 0..100", () => {
    const run = createRun([0], 0, 1);
    addPressure(run, 200);
    expect(run.pressureValue).toBe(100);
    addPressure(run, -500);
    expect(run.pressureValue).toBe(0);
  });
});

describe("apply pre-race effects", () => {
  function defOf(id: string) {
    return PRE_RACE_EVENTS.find((e) => e.id === id)!;
  }

  test("stable tonic boosts the player's temp speed/cornering", () => {
    const run = createRun([0], 0, 1);
    applyPreRaceEvent(run, defOf("pre_stable_tonic"));
    expect(run.raceTempPlayerSpeedBonus).toBeCloseTo(0.35, 5);
    expect(run.raceTempPlayerCorneringBonus).toBeCloseTo(0.25, 5);
  });

  test("crowded track adds reward bonus and more events", () => {
    const run = createRun([0], 0, 1);
    applyPreRaceEvent(run, defOf("pre_crowded_track"));
    expect(run.raceTempRewardBonus).toBe(2);
    expect(run.raceTempEventChanceDelta).toBeCloseTo(0.05, 5);
  });

  test("bookmaker inspection: low pressure adds pressure, high pressure costs coins", () => {
    const low = createRun([0], 0, 1);
    applyPreRaceEvent(low, defOf("event_bookmaker_inspection"));
    expect(low.pressureValue).toBe(5);

    const high = createRun([0], 0, 1);
    high.pressureValue = 60; // level 2
    high.budget = 10;
    applyPreRaceEvent(high, defOf("event_bookmaker_inspection"));
    expect(high.budget).toBe(8);
    expect(high.pressureValue).toBe(50);
  });

  test("power outage sets blackout rule for the race", () => {
    const run = createRun([0], 0, 1);
    applyPreRaceEvent(run, defOf("event_power_outage"));
    expect(run.raceTempRuleFlags).toContain("rule_blackout");
  });
});

describe("apply post-race effects", () => {
  function defOf(id: string) {
    return POST_RACE_EVENTS.find((e) => e.id === id)!;
  }

  test("sponsor tip pays more for a podium finish", () => {
    const podium = createRun([0], 0, 1);
    podium.budget = 5;
    applyPostRaceEvent(podium, defOf("post_sponsor_tip"), 2);
    expect(podium.budget).toBe(7);

    const back = createRun([0], 0, 1);
    back.budget = 5;
    applyPostRaceEvent(back, defOf("post_sponsor_tip"), 5);
    expect(back.budget).toBe(6);
  });

  test("illegal mod deal routes the speed gain into the next race + heavy pressure", () => {
    const run = createRun([0], 0, 1);
    applyPostRaceEvent(run, defOf("event_illegal_mod_deal"), 3);
    expect(run.eventSpeedMod).toBeGreaterThan(0);
    expect(run.pressureValue).toBe(14);
  });
});

describe("aftereffects", () => {
  test("food crumbs improve next-race speed/stamina, clamped", () => {
    const run = createRun([0], 0, 1);
    applyRaceAftereffects(run, ["food", "food"]);
    expect(run.eventSpeedMod).toBeCloseTo(0.16, 5);
    expect(run.eventStaminaMod).toBeCloseTo(0.24, 5);

    const many = createRun([0], 0, 1);
    applyRaceAftereffects(many, new Array(50).fill("food"));
    expect(many.eventSpeedMod).toBeLessThanOrEqual(0.8);
  });
});

describe("resolve idempotency", () => {
  test("pre-race resolution applies once per race index", () => {
    const run = createRun([0], 0, 42);
    const payload = resolvePreRaceEvent(run);
    expect(PRE_IDS).toContain(payload.id);
    const budgetAfterFirst = run.budget;
    const pressureAfterFirst = run.pressureValue;
    const again = resolvePreRaceEvent(run);
    expect(again.id).toBe(payload.id);
    expect(run.budget).toBe(budgetAfterFirst);
    expect(run.pressureValue).toBe(pressureAfterFirst);
  });

  test("pre-race resolution resets stale temp modifiers first", () => {
    const run = createRun([0], 0, 7);
    run.raceTempWinOddsMult = 9;
    run.raceTempRewardBonus = 99;
    resolvePreRaceEvent(run);
    // Nach Reset darf der alte Muellwert nicht ueberleben.
    expect(run.raceTempWinOddsMult).toBeLessThan(9);
    expect(run.raceTempRewardBonus).toBeLessThan(99);
  });

  test("post-race resolution applies once per race index", () => {
    const run = createRun([0], 0, 99);
    const payload = resolvePostRaceEvent(run, 1);
    const budgetAfterFirst = run.budget;
    const pressureAfterFirst = run.pressureValue;
    const again = resolvePostRaceEvent(run, 1);
    expect(again.id).toBe(payload.id);
    expect(run.budget).toBe(budgetAfterFirst);
    expect(run.pressureValue).toBe(pressureAfterFirst);
  });
});

describe("broke stipend", () => {
  test("rescues once when budget hits zero, then lets you fail", () => {
    const run = createRun([0], 0, 1);
    run.budget = 0;
    expect(grantBrokeStipendIfNeeded(run)).toBe(BROKE_STIPEND);
    expect(run.budget).toBe(BROKE_STIPEND);
    // Zweiter Versuch bei erneutem 0-Budget: keine Rettung mehr.
    run.budget = 0;
    expect(grantBrokeStipendIfNeeded(run)).toBe(0);
    expect(run.budget).toBe(0);
  });

  test("does nothing while budget is positive", () => {
    const run = createRun([0], 0, 1);
    run.budget = 5;
    expect(grantBrokeStipendIfNeeded(run)).toBe(0);
    expect(run.budget).toBe(5);
  });
});

describe("pressure lever via race offers", () => {
  test("safe meeting lowers pressure, risky raises it", () => {
    const safe = createRun([0], 0, 1);
    safe.pressureValue = 30;
    selectRaceOffer(safe, { id: "x", trackId: safe.trackIds[0], risk: "safe", budgetBonus: 0, isBoss: false });
    expect(safe.pressureValue).toBe(30 + OFFER_PRESSURE.safe);

    const risky = createRun([0], 0, 1);
    risky.pressureValue = 30;
    selectRaceOffer(risky, { id: "y", trackId: risky.trackIds[0], risk: "risky", budgetBonus: 2, isBoss: false });
    expect(risky.pressureValue).toBe(30 + OFFER_PRESSURE.risky);
  });
});

describe("buildMods integration", () => {
  test("race-temp + variance flow into RunMods", () => {
    const run: RunState = createRun([0], 0, 1);
    run.raceIndex = 2;
    run.raceTempWinOddsMult = 1.08;
    run.raceTempPlayerSpeedBonus = 0.35;
    run.raceTempRuleFlags = ["rule_blackout"];
    const mods = buildMods(run);
    expect(mods.raceTempWinOddsMult).toBeCloseTo(1.08, 5);
    expect(mods.raceTempPlayerSpeedBonus).toBeCloseTo(0.35, 5);
    expect(mods.varianceScale).toBeCloseTo(raceVarianceScale(run), 5);
    expect(mods.specialRuleFlags).toContain("rule_blackout");
  });
});
