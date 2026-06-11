import { describe, expect, test } from "vitest";
import { bossTrack, standardTracks } from "../src/data";
import { generateRaceOffers } from "../src/engine/offers";

describe("generateRaceOffers", () => {
  test("creates three deterministic non-boss offers for a normal race", () => {
    const first = generateRaceOffers(1234, 0, 3, standardTracks, bossTrack);
    const second = generateRaceOffers(1234, 0, 3, standardTracks, bossTrack);

    expect(first).toEqual(second);
    expect(first).toHaveLength(3);
    expect(new Set(first.map((offer) => offer.trackId)).size).toBe(3);
    expect(first.every((offer) => !offer.isBoss)).toBe(true);
    expect(first.map((offer) => offer.risk)).toEqual(["safe", "balanced", "risky"]);
  });

  test("uses the boss track for the final race", () => {
    const offers = generateRaceOffers(1234, 2, 3, standardTracks, bossTrack);

    expect(offers).toHaveLength(1);
    expect(offers[0].isBoss).toBe(true);
    expect(offers[0].trackId).toBe(bossTrack?.id);
    expect(offers[0].risk).toBe("boss");
  });
});
