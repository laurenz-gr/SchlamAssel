import { describe, expect, test } from "vitest";
import { upgradeById } from "../src/data";
import { createRun, buildMods } from "../src/state/runState";
import { shopOffersForRun, canBuy, buyUpgrade } from "../src/state/shop";

describe("shop offers", () => {
  test("offers are deterministic and exclude unsupported effects", () => {
    const a = shopOffersForRun(createRun(0, 4242));
    const b = shopOffersForRun(createRun(0, 4242));
    expect(a.map((u) => u.id)).toEqual(b.map((u) => u.id));
    expect(a.length).toBe(3);
    expect(a.every((u) => u.effectKind !== "extra_trait_slot")).toBe(true);
  });
});

describe("buying upgrades", () => {
  test("persistent upgrade is deducted, owned, and changes mods", () => {
    const run = createRun(0, 1);
    const moisture = upgradeById("moisture_fit")!;
    const before = run.budget;

    expect(canBuy(run, moisture)).toBe(true);
    buyUpgrade(run, moisture);

    expect(run.budget).toBe(before - moisture.cost);
    expect(run.boughtUpgradeIds).toContain("moisture_fit");
    expect(buildMods(run).moistureFitBonus).toBeCloseTo(moisture.effectValue, 5);
  });

  test("relic sets its run-mod flag", () => {
    const run = createRun(0, 1);
    buyUpgrade(run, upgradeById("relic_fog")!);
    expect(buildMods(run).relicFogSprayer).toBe(true);
  });

  test("next-race budget upgrade is consumable and adjusts budget directly", () => {
    const run = createRun(0, 1);
    const budgetUp = upgradeById("budget_next")!;
    const before = run.budget;

    buyUpgrade(run, budgetUp);

    expect(run.budget).toBe(before - budgetUp.cost + budgetUp.effectValue);
    expect(run.boughtUpgradeIds).not.toContain("budget_next");
  });

  test("cannot buy what you cannot afford", () => {
    const run = createRun(0, 1);
    run.budget = 0;
    expect(canBuy(run, upgradeById("relic_cork")!)).toBe(false);
  });
});
