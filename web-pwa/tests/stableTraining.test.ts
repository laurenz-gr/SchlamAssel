import { describe, expect, test } from "vitest";
import {
  applyStableChoice,
  emptyTraining,
  trainingDisplayChips
} from "../src/state/stableTraining";

describe("stableTraining", () => {
  test("applyStableChoice setzt Godot-Werte für Sprint/Kurve/Ausdauer", () => {
    const t = emptyTraining();
    applyStableChoice(t, "sprint");
    expect(t.speed).toBeCloseTo(0.35);
    expect(t.acceleration).toBeCloseTo(0.7);

    applyStableChoice(t, "corners");
    expect(t.cornering).toBeCloseTo(0.8);

    applyStableChoice(t, "stamina");
    expect(t.stamina).toBeCloseTo(0.9);
  });

  test("trainingDisplayChips zeigt nur relevante positive Werte", () => {
    const t = emptyTraining();
    expect(trainingDisplayChips(t)).toEqual([]);

    applyStableChoice(t, "sprint");
    const chips = trainingDisplayChips(t);
    expect(chips.map((c) => c.labelKey).sort()).toEqual(["STABLE_CHIP_ACCEL", "STABLE_CHIP_SPEED"]);
  });
});
