import { describe, it, expect } from "vitest";
import { ASSELS, TRACKS, bossTrack } from "../src/data";
import { neutralMods } from "../src/domain/types";
import { simulateToEnd } from "../src/engine/simulate";

describe("simulate", () => {
  it("ist deterministisch bei gleichem Seed", () => {
    const a = simulateToEnd(ASSELS, TRACKS[0], neutralMods(0, 0), 0, 999);
    const b = simulateToEnd(ASSELS, TRACKS[0], neutralMods(0, 0), 0, 999);
    expect(a.order).toEqual(b.order);
  });

  it("liefert eine vollständige Permutation des Feldes", () => {
    const { order } = simulateToEnd(ASSELS, TRACKS[0], neutralMods(0, 0), 0, 1234);
    expect(order.slice().sort((x, y) => x - y)).toEqual(ASSELS.map((_, i) => i));
  });

  it("verschiedene Seeds erzeugen i. d. R. verschiedene Sieger", () => {
    const winners = new Set<number>();
    for (let s = 1; s <= 30; s++) {
      winners.add(simulateToEnd(ASSELS, TRACKS[0], neutralMods(0, 0), 0, s * 17).order[0]);
    }
    expect(winners.size).toBeGreaterThan(1);
  });

  it("Boss-Strecke läuft ohne Fehler durch", () => {
    const track = bossTrack ?? TRACKS[0];
    const mods = neutralMods(0, 0);
    mods.specialRuleFlags.push("rule_boss_phases");
    const { order } = simulateToEnd(ASSELS, track, mods, 0, 55);
    expect(order.length).toBe(ASSELS.length);
  });
});
