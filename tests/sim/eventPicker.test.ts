import { describe, it, expect } from "vitest";
import type { RaceParticipant, SegmentKind, TrackProfile } from "../../src/domain/types.js";
import { EVENTS } from "../../src/sim/events.js";
import { pickEvent, shouldBlockPredatorNext } from "../../src/sim/eventPicker.js";

const track: TrackProfile = {
  id: "t-test",
  length: "mittel",
  humidity: 0.5,
  substrate: "erde",
  narrowness: 0.3,
  hazardDensity: 0.3,
  tags: [],
};

const participants: RaceParticipant[] = [];

/** Deterministic: always picks first weighted slot (same as rng.next() === 0) */
const rngZero = { next: () => 0 };

describe("pickEvent", () => {
  it("with blockPredatorNext, never picks predator when a non-predator pool exists", () => {
    const kinds: SegmentKind[] = [
      "Gerade",
      "Kurve",
      "Hindernis",
      "Gruppe",
      "Umwelt",
      "Spezial",
      "Schluss",
    ];
    for (const segmentKind of kinds) {
      const candidates = EVENTS.filter((e) => e.segmentKinds.includes(segmentKind));
      const pool = candidates.filter((e) => e.category !== "predator");
      if (pool.length === 0) continue;

      const picked = pickEvent({
        segmentKind,
        track,
        participants,
        rng: rngZero,
        blockPredatorNext: true,
      });
      expect(picked.category).not.toBe("predator");
    }
  });

  it("is stable with rng always 0 for a fixed segment (deterministic pick)", () => {
    const first = pickEvent({
      segmentKind: "Gerade",
      track,
      participants,
      rng: rngZero,
      blockPredatorNext: false,
    });
    const second = pickEvent({
      segmentKind: "Gerade",
      track,
      participants,
      rng: rngZero,
      blockPredatorNext: false,
    });
    expect(first.id).toBe(second.id);
  });
});

describe("shouldBlockPredatorNext", () => {
  it("returns true when last pick was a predator event", () => {
    const predator = EVENTS.find((e) => e.category === "predator");
    expect(predator).toBeDefined();
    expect(shouldBlockPredatorNext(predator!)).toBe(true);
  });

  it("returns false for non-predator events", () => {
    const terrain = EVENTS.find((e) => e.category === "terrain");
    expect(terrain).toBeDefined();
    expect(shouldBlockPredatorNext(terrain!)).toBe(false);
  });
});
