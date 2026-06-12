import { describe, expect, test } from "vitest";
import {
  START_TEAM_SIZE,
  buildMods,
  createRun,
  raceOffersForRun,
  selectRaceOffer,
  setActiveAssel,
  trainingFor,
  withRunDefaults
} from "../src/state/runState";
import { applyStableChoice } from "../src/state/stableTraining";

describe("runState race offers", () => {
  test("selects an offer as the current race track and applies its bonus", () => {
    const run = createRun([0, 1, 2], 0, 1234);
    const offer = raceOffersForRun(run).find((candidate) => candidate.budgetBonus > 0);

    expect(offer).toBeDefined();
    selectRaceOffer(run, offer!);

    expect(run.trackIds[run.raceIndex]).toBe(offer!.trackId);
    expect(run.budget).toBe(12 + offer!.budgetBonus);
  });
});

describe("runState stable", () => {
  test("createRun legt Stall-Team und leeres Training pro Assel an", () => {
    const run = createRun([2, 0, 4], 4, 99);
    expect(run.ownedAsselIndexes).toEqual([0, 2, 4]);
    expect(run.playerAsselIndex).toBe(4);
    expect(Object.keys(run.asselTraining).sort()).toEqual(["0", "2", "4"]);
    expect(run.asselTraining["4"].speed).toBe(0);
  });

  test("buildMods nutzt nur Training der aktiven Assel", () => {
    const run = createRun([0, 1], 0, 1);
    applyStableChoice(trainingFor(run, 0), "sprint");
    applyStableChoice(trainingFor(run, 1), "stamina");

    const modsActive0 = buildMods(run);
    expect(modsActive0.playerTrainingSpeed).toBeGreaterThan(0);
    expect(modsActive0.playerTrainingStamina).toBe(0);

    setActiveAssel(run, 1);
    const modsActive1 = buildMods(run);
    expect(modsActive1.playerTrainingSpeed).toBe(0);
    expect(modsActive1.playerTrainingStamina).toBeGreaterThan(0);
  });

  test("setActiveAssel erlaubt nur Stall-Asseln", () => {
    const run = createRun([0, 1], 0, 1);
    expect(setActiveAssel(run, 1)).toBe(true);
    expect(run.playerAsselIndex).toBe(1);
    expect(setActiveAssel(run, 5)).toBe(false);
    expect(run.playerAsselIndex).toBe(1);
  });

  test("withRunDefaults migriert v1-Save mit globalem Training", () => {
    const v1 = {
      version: 1,
      seed: 42,
      raceIndex: 1,
      racesTotal: START_TEAM_SIZE,
      budget: 8,
      playerAsselIndex: 2,
      training: { speed: 1.1, acceleration: 0.4, stamina: 0.2, cornering: 0.6 },
      trackIds: ["a", "b", "c"],
      boughtUpgradeIds: [],
      lastResult: null,
      finished: false,
      outcome: null
    };
    const migrated = withRunDefaults(v1 as never);
    expect(migrated.version).toBe(2);
    expect(migrated.ownedAsselIndexes).toEqual([2]);
    expect(migrated.asselTraining["2"].speed).toBeCloseTo(1.1);
    expect(migrated.asselTraining["2"].cornering).toBeCloseTo(0.6);
    expect(migrated.budget).toBe(8);
    expect(migrated.raceIndex).toBe(1);
  });
});

