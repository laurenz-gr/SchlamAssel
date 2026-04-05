import { describe, it, expect } from "vitest";
import { parseBetTarget } from "../../src/cli/parseBet.js";
import type { RaceParticipant } from "../../src/domain/types.js";

const z = { sprint: 0, endurance: 0, grip: 0, nerves: 0, mass: 0, instinct: 0 };
const participants: RaceParticipant[] = [
  { id: "p1", name: "Glibber", archetype: "Feuchtigkeitsliebhaber", traits: [], stats: { ...z } },
  { id: "p2", name: "Korkix", archetype: "Trocken_Resistent", traits: [], stats: { ...z } },
];

describe("parseBetTarget", () => {
  it("akzeptiert p1–p4 (Groß/Klein)", () => {
    expect(parseBetTarget("p1", participants)).toEqual({ ok: true, participantId: "p1" });
    expect(parseBetTarget("P2", participants)).toEqual({ ok: true, participantId: "p2" });
  });

  it("akzeptiert exakten Namen case-insensitive", () => {
    expect(parseBetTarget("glibber", participants)).toEqual({ ok: true, participantId: "p1" });
    expect(parseBetTarget("KORKIX", participants)).toEqual({ ok: true, participantId: "p2" });
  });

  it("lehnt leer und unbekannt ab", () => {
    expect(parseBetTarget("  ", participants).ok).toBe(false);
    expect(parseBetTarget("p9", participants).ok).toBe(false);
    expect(parseBetTarget("Niemand", participants).ok).toBe(false);
  });
});
