import { Rng } from "./rng";
import type { Track } from "../domain/types";

export type RaceOfferRisk = "safe" | "balanced" | "risky" | "boss";

export interface RaceOffer {
  id: string;
  trackId: string;
  risk: RaceOfferRisk;
  budgetBonus: number;
  isBoss: boolean;
}

const NORMAL_RISKS: RaceOfferRisk[] = ["safe", "balanced", "risky"];
const RISK_BONUS: Record<RaceOfferRisk, number> = {
  safe: 0,
  balanced: 1,
  risky: 2,
  boss: 0
};

export function generateRaceOffers(
  runSeed: number,
  raceIndex: number,
  racesTotal: number,
  tracks: readonly Track[],
  boss?: Track
): RaceOffer[] {
  if (raceIndex >= racesTotal - 1 && boss) {
    return [{
      id: `${raceIndex}:boss:${boss.id}`,
      trackId: boss.id,
      risk: "boss",
      budgetBonus: RISK_BONUS.boss,
      isBoss: true
    }];
  }

  const rng = new Rng((Math.imul(runSeed >>> 0, 1103515245) ^ Math.imul(raceIndex + 1, 2246822519)) >>> 0);
  const pool = tracks.filter((track) => !track.isBoss);
  const shuffled = pool.slice();
  for (let i = shuffled.length - 1; i > 0; i--) {
    const j = Math.floor(rng.next() * (i + 1));
    [shuffled[i], shuffled[j]] = [shuffled[j], shuffled[i]];
  }

  return NORMAL_RISKS.slice(0, Math.min(3, shuffled.length)).map((risk, index) => {
    const track = shuffled[index];
    return {
      id: `${raceIndex}:${risk}:${track.id}`,
      trackId: track.id,
      risk,
      budgetBonus: RISK_BONUS[risk],
      isBoss: false
    };
  });
}
