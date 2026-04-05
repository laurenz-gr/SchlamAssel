import { describe, it, expect } from "vitest";
import { EVENTS } from "../../src/sim/events.js";

/** Mirrors SegmentKind in domain/types – used only for validation */
const SEGMENT_KINDS = [
  "Gerade",
  "Kurve",
  "Hindernis",
  "Gruppe",
  "Umwelt",
  "Spezial",
  "Schluss",
] as const;

type SegmentKind = (typeof SEGMENT_KINDS)[number];

function isSegmentKind(s: string): s is SegmentKind {
  return (SEGMENT_KINDS as readonly string[]).includes(s);
}

describe("EVENTS", () => {
  it("every event has a unique id", () => {
    const ids = EVENTS.map((e) => e.id);
    expect(new Set(ids).size).toBe(ids.length);
  });

  it("every event has non-empty segmentKinds and valid SegmentKind values", () => {
    for (const ev of EVENTS) {
      expect(ev.segmentKinds.length).toBeGreaterThan(0);
      for (const sk of ev.segmentKinds) {
        expect(isSegmentKind(sk)).toBe(true);
      }
    }
  });
});
