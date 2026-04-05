import { describe, it, expect } from "vitest";
import { simulateRace } from "../../src/sim/simulateRace.js";
import type { RaceParticipant, TrackProfile } from "../../src/domain/types.js";

const track: TrackProfile = {
  id: "t",
  length: "kurz",
  humidity: 0.5,
  substrate: "Erde",
  narrowness: 0.3,
  hazardDensity: 0.2,
  tags: [],
};

const participants: RaceParticipant[] = [
  {
    id: "a",
    name: "A",
    archetype: "Sprinter",
    traits: [],
    stats: { sprint: 5, endurance: 5, grip: 5, nerves: 3, mass: 4, instinct: 4 },
  },
  {
    id: "b",
    name: "B",
    archetype: "Sprinter",
    traits: [],
    stats: { sprint: 5, endurance: 5, grip: 5, nerves: 3, mass: 4, instinct: 4 },
  },
];

describe("simulateRace", () => {
  it("same seed yields same final order", () => {
    const r1 = simulateRace({ track, participants, seed: 99 });
    const r2 = simulateRace({ track, participants, seed: 99 });
    expect(r1.finalOrder).toEqual(r2.finalOrder);
  });
});
