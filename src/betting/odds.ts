import type { RaceParticipant, TrackProfile } from "../domain/types.js";

function archetypeTrackBonus(p: RaceParticipant, track: TrackProfile): number {
  let b = 0;
  if (p.archetype === "Feuchtigkeitsliebhaber" && track.humidity > 0.55) b += 2;
  if (p.archetype === "Trocken_Resistent" && track.humidity < 0.45) b += 1.5;
  if (p.archetype === "Tunnel_Assel" && track.tags.includes("mulm")) b += 1.2;
  if (p.archetype === "Panzer_Assel" && track.hazardDensity > 0.35) b += 1;
  return b;
}

function baseScore(p: RaceParticipant, track: TrackProfile): number {
  const s = p.stats;
  const raw = s.sprint + s.endurance + s.grip + s.instinct * 0.5 - s.nerves * 0.2;
  return raw + archetypeTrackBonus(p, track);
}

/** Heuristische Sieg-Wahrscheinlichkeiten (MVP), summieren zu 1 */
export function estimateWinProbabilities(
  participants: RaceParticipant[],
  track: TrackProfile,
): Record<string, number> {
  const scores: Record<string, number> = {};
  for (const p of participants) {
    scores[p.id] = Math.max(0.15, baseScore(p, track));
  }
  const sum = Object.values(scores).reduce((a, b) => a + b, 0);
  const out: Record<string, number> = {};
  for (const p of participants) {
    out[p.id] = scores[p.id]! / sum;
  }
  return out;
}

/** Dezimalquote (einfach): 1 / (p + spread) */
export function displayDecimalOdds(prob: number, spread = 0.06): number {
  const p = Math.max(0.02, Math.min(0.95, prob));
  return Math.round((1 / (p + spread)) * 100) / 100;
}
