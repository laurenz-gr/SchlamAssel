import { describe, it, expect } from "vitest";
import type { RaceParticipant, TrackProfile } from "../../src/domain/types.js";

describe("domain types", () => {
  it("RaceParticipant carries archetype and traits", () => {
    const p: RaceParticipant = {
      id: "assel-1",
      name: "Test-Assel",
      archetype: "Sprinter",
      traits: ["wachsam", "zäh"],
      stats: {
        sprint: 8,
        endurance: 6,
        grip: 7,
        nerves: 5,
        mass: 4,
        instinct: 6,
      },
    };
    expect(p.archetype).toBe("Sprinter");
    expect(p.traits).toEqual(["wachsam", "zäh"]);
  });

  it("TrackProfile carries tags and length", () => {
    const t: TrackProfile = {
      id: "strecke-mulm",
      length: "mittel",
      humidity: 0.62,
      substrate: "Moos-Lehm",
      narrowness: 0.4,
      hazardDensity: 0.35,
      tags: ["mulm", "nass"],
    };
    expect(t.tags).toContain("mulm");
    expect(t.length).toBe("mittel");
  });
});
