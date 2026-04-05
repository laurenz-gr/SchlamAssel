import { describe, it, expect } from "vitest";
import type { RaceParticipant, TrackProfile } from "../../src/domain/types.js";
import { estimateWinProbabilities } from "../../src/betting/odds.js";

const track: TrackProfile = {
  id: "t-odds",
  length: "kurz",
  humidity: 0.5,
  substrate: "sand",
  narrowness: 0.2,
  hazardDensity: 0.2,
  tags: [],
};

describe("estimateWinProbabilities", () => {
  it("probabilities sum to 1 within numerical tolerance", () => {
    const participants: RaceParticipant[] = [
      {
        id: "a",
        name: "A",
        archetype: "Sprinter",
        traits: [],
        stats: { sprint: 6, endurance: 6, grip: 6, nerves: 5, mass: 5, instinct: 5 },
      },
      {
        id: "b",
        name: "B",
        archetype: "Sprinter",
        traits: [],
        stats: { sprint: 7, endurance: 7, grip: 7, nerves: 5, mass: 5, instinct: 5 },
      },
    ];
    const probs = estimateWinProbabilities(participants, track);
    const sum = Object.values(probs).reduce((x, y) => x + y, 0);
    expect(Math.abs(sum - 1)).toBeLessThan(1e-6);
  });

  it("strictly higher base stats on same track yields higher or equal win probability", () => {
    const weaker: RaceParticipant = {
      id: "weak",
      name: "Schwach",
      archetype: "Kletterer",
      traits: [],
      stats: { sprint: 4, endurance: 4, grip: 4, nerves: 6, mass: 5, instinct: 4 },
    };
    const stronger: RaceParticipant = {
      id: "strong",
      name: "Stark",
      archetype: "Kletterer",
      traits: [],
      stats: { sprint: 9, endurance: 9, grip: 9, nerves: 4, mass: 5, instinct: 9 },
    };
    const probs = estimateWinProbabilities([weaker, stronger], track);
    expect(probs["strong"]!).toBeGreaterThanOrEqual(probs["weak"]!);
  });
});
