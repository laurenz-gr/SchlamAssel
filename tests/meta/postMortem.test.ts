import { describe, it, expect } from "vitest";
import type { RaceLogEntry, RaceParticipant, TrackProfile } from "../../src/domain/types.js";
import { buildPostMortem } from "../../src/meta/postMortem.js";

describe("buildPostMortem", () => {
  it("mentions Vogelschatten and Instinct when predator delta is strongly negative", () => {
    const track: TrackProfile = {
      id: "t1",
      length: "mittel",
      humidity: 0.5,
      substrate: "erde",
      narrowness: 0.3,
      hazardDensity: 0.5,
      tags: [],
    };
    const participant: RaceParticipant = {
      id: "p1",
      name: "Testi",
      archetype: "Sprinter",
      traits: [],
      stats: { sprint: 6, endurance: 6, grip: 6, nerves: 5, mass: 4, instinct: 3 },
    };
    const log: RaceLogEntry[] = [
      {
        segmentIndex: 2,
        segmentKind: "Umwelt",
        eventId: "vogelschatten",
        eventLabel: "Vogelschatten",
        deltas: { p1: -2.5 },
        notes: [],
      },
    ];
    const lines = buildPostMortem({
      track,
      participant,
      log,
      finalOrder: ["other", "p1"],
    });
    const text = lines.join(" ");
    expect(text).toContain("Vogelschatten");
    expect(text).toContain("Instinkt");
  });
});
