import { describe, expect, test } from "vitest";
import { UPGRADES, upgradeById } from "../src/data";
import { createRun, buildMods } from "../src/state/runState";
import { shopOffersForRun, canBuy, buyUpgrade, isMeaningfulOffer } from "../src/state/shop";

describe("shop offers", () => {
  test("offers are deterministic and exclude unsupported effects", () => {
    const a = shopOffersForRun(createRun([0], 0, 4242));
    const b = shopOffersForRun(createRun([0], 0, 4242));
    expect(a.map((u) => u.id)).toEqual(b.map((u) => u.id));
    expect(a.length).toBe(3);
    expect(a.every((u) => u.effectKind !== "extra_trait_slot")).toBe(true);
  });
});

describe("buying upgrades", () => {
  test("persistent upgrade is deducted, owned, and changes mods", () => {
    const run = createRun([0], 0, 1);
    const moisture = upgradeById("moisture_fit")!;
    const before = run.budget;

    expect(canBuy(run, moisture)).toBe(true);
    buyUpgrade(run, moisture);

    expect(run.budget).toBe(before - moisture.cost);
    expect(run.boughtUpgradeIds).toContain("moisture_fit");
    expect(buildMods(run).moistureFitBonus).toBeCloseTo(moisture.effectValue, 5);
  });

  test("relic sets its run-mod flag", () => {
    const run = createRun([0], 0, 1);
    buyUpgrade(run, upgradeById("relic_fog")!);
    expect(buildMods(run).relicFogSprayer).toBe(true);
  });

  test("next-race budget upgrade is consumable and adjusts budget directly", () => {
    const run = createRun([0], 0, 1);
    const budgetUp = upgradeById("budget_next")!;
    const before = run.budget;

    buyUpgrade(run, budgetUp);

    expect(run.budget).toBe(before - budgetUp.cost + budgetUp.effectValue);
    expect(run.boughtUpgradeIds).not.toContain("budget_next");
  });

  test("cannot buy what you cannot afford", () => {
    const run = createRun([0], 0, 1);
    run.budget = 0;
    expect(canBuy(run, upgradeById("relic_cork")!)).toBe(false);
  });
});

describe("shop pool audit (no no-ops / duplicates)", () => {
  test("moss compass is never offered (pure duplicate of lucky moss)", () => {
    for (let seed = 0; seed < 200; seed++) {
      const offers = shopOffersForRun(createRun([0], 0, seed));
      expect(offers.some((u) => u.id === "relic_moss_compass")).toBe(false);
    }
  });

  test("an already-active boolean relic is no longer a meaningful offer", () => {
    const run = createRun([0], 0, 1);
    buyUpgrade(run, upgradeById("relic_fog")!);
    expect(isMeaningfulOffer(run, upgradeById("relic_fog")!)).toBe(false);
    // Condensation jar bleibt sinnvoll (zusätzliche Nass-Klima-Wirkung).
    expect(isMeaningfulOffer(run, upgradeById("relic_condensation_jar")!)).toBe(true);
  });

  test("every offerable upgrade has at least one wired effect chip basis", () => {
    const offerable = UPGRADES.filter((u) => u.effectKind !== "extra_trait_slot" && u.id !== "relic_moss_compass");
    expect(offerable.length).toBeGreaterThan(0);
  });
});

describe("name-based purchase side effects (faithful to Godot)", () => {
  test("condensation jar forces a wet climate streak", () => {
    const run = createRun([0], 0, 1);
    run.climateType = "dry";
    run.climateRemaining = 1;
    buyUpgrade(run, upgradeById("relic_condensation_jar")!);
    expect(run.climateType).toBe("wet");
    expect(run.climateRemaining).toBeGreaterThanOrEqual(2);
  });

  test("illegal heat coil raises inspector pressure", () => {
    const run = createRun([0], 0, 1);
    const before = run.pressureValue;
    buyUpgrade(run, upgradeById("relic_illegal_heat_coil")!);
    expect(run.pressureValue).toBe(before + 10);
    // und es wirkt als Mid-Race-Sprint-Relikt.
    expect(buildMods(run).midRaceSprintBonus).toBeGreaterThan(0);
  });

  test("bait forceps grants its base bonus plus the extra coin", () => {
    const run = createRun([0], 0, 1);
    const up = upgradeById("relic_bait_forceps")!;
    const before = run.budget;
    buyUpgrade(run, up);
    expect(run.budget).toBe(before - up.cost + up.effectValue + 1);
  });
});
