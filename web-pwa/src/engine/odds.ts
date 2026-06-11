// Port von godot/scripts/managers/odds_calculator.gd (Stufe-1-relevante Teile).
// Quoten aus Stats, Streckenfit, Traits + kleine Zufallskomponente + Run-Modifikatoren.
import type { Assel, Track, RunMods } from "../domain/types";
import { asselTraits } from "../data";
import type { Rng } from "./rng";

const BASE_NOISE = 0.08;
const PLACE_EXTRA_OVERROUND = 2.2;

const snap1 = (x: number) => Math.round(x * 10) / 10;
const clampf = (x: number, lo: number, hi: number) => Math.min(hi, Math.max(lo, x));

export function trackFitScore(a: Assel, t: Track, moistureBonus: number): number {
  const moistureFit = 1.0 - Math.abs(a.moistureAffinity + moistureBonus - t.humidity);
  let surfFit: number;
  switch (t.surface) {
    case "moss":
      surfFit = a.surfaceAffinityMoss;
      break;
    case "bark":
      surfFit = a.surfaceAffinityBark;
      break;
    case "gravel":
      surfFit = a.surfaceAffinityGravel;
      break;
    default:
      // cardboard / lamp_arena -> gemischt (wie Godot _surface_key "mixed")
      surfFit = (a.surfaceAffinityMoss + a.surfaceAffinityBark + a.surfaceAffinityGravel) / 3.0;
  }
  const turnFit = a.cornering * 0.12 * t.turnCount;
  const heatStress = Math.max(0.0, t.temperature - 0.55) * (1.0 - a.moistureAffinity * 0.5);
  return moistureFit * 2.2 + surfFit * 2.0 + turnFit - heatStress * 1.4;
}

export function traitScoreBonus(a: Assel, t: Track): number {
  let s = 0.0;
  for (const tr of asselTraits(a)) {
    s += tr.moistureScoreBonus * t.humidity;
    s += tr.mossAffinityBonus * (t.surface === "moss" ? 1.0 : 0.35);
    s += tr.barkAffinityBonus * (t.surface === "bark" ? 1.0 : 0.35);
    s += tr.gravelAffinityBonus * (t.surface === "gravel" ? 1.0 : 0.35);
    s += tr.corneringBonus * t.turnCount * 0.15;
    s += tr.narrowTrackBonus * (t.surface === "cardboard" ? 1.0 : 0.2);
    if (tr.heatPenaltyMult !== 0.0 && t.temperature > 0.55) {
      s += tr.heatPenaltyMult * (t.temperature - 0.55) * 3.0;
    }
  }
  return s;
}

function hasTrait(a: Assel, key: string): boolean {
  return a.traits.includes(key);
}

function synergyBonus(a: Assel, t: Track, run: RunMods, asselIndex: number): number {
  let s = 0.0;
  if (run.relicFogSprayer && hasTrait(a, "mooslaeufer")) s += 0.45 * t.humidity;
  if (run.relicCorkTraining && (t.surface === "bark" || t.surface === "cardboard")) {
    if (hasTrait(a, "einroller") || hasTrait(a, "tunnelblick")) s += 0.55;
  }
  if (run.midRaceSprintBonus > 0.0 && a.acceleration >= 5.5) s += 0.35;
  if (run.outsiderOddsBonus > 0.0 && hasTrait(a, "pulkgeist")) s += 0.2;
  if (asselIndex === run.playerAsselIndex) {
    s += run.playerTrainingSpeed * 0.3;
    s += run.playerTrainingAcceleration * 0.28;
    s += run.playerTrainingStamina * 0.24;
    s += run.playerTrainingCornering * 0.24;
  }
  return s;
}

export function basePerformance(
  a: Assel,
  t: Track,
  run: RunMods,
  rng: Rng,
  asselIndex: number
): number {
  let speed = a.baseSpeed;
  let acc = a.acceleration;
  let sta = a.stamina;
  let corner = a.cornering;
  let moistureBonus = run.moistureFitBonus;
  if (asselIndex === run.playerAsselIndex) {
    speed += run.playerTrainingSpeed;
    acc += run.playerTrainingAcceleration;
    sta += run.playerTrainingStamina;
    corner += run.playerTrainingCornering;
    speed += run.raceTempPlayerSpeedBonus;
    corner += run.raceTempPlayerCorneringBonus;
    speed += run.eventSpeedMod;
    acc += run.eventAccelerationMod;
    sta += run.eventStaminaMod;
    corner += run.eventCorneringMod;
    moistureBonus += run.eventMoistureMod;
  }
  const core = speed * 0.35 + sta * 0.25 + corner * 0.2 + acc * 0.2;
  let fit = trackFitScore(a, t, moistureBonus);
  if (run.relicFogSprayer) fit += 0.35 * t.humidity;
  if (run.relicCorkTraining && t.surface === "bark") fit += 0.6;
  const traits = traitScoreBonus(a, t);
  const synergy = synergyBonus(a, t, run, asselIndex);
  const noiseScale = BASE_NOISE + t.hazards * 0.008 + t.eventChance * 0.03;
  let noise = (rng.next() - 0.5) * 2.0 * noiseScale;
  if (run.relicLuckyMoss && rng.next() < 0.25) noise += 0.12;
  return core + fit + traits + synergy + noise;
}

export function winProbabilities(assels: Assel[], track: Track, run: RunMods, rng: Rng): number[] {
  const raw = assels.map((a, i) => Math.exp(basePerformance(a, track, run, rng, i)));
  const sum = raw.reduce((acc, v) => acc + v, 0);
  if (sum <= 0) return assels.map(() => 1 / assels.length);
  return raw.map((v) => v / sum);
}

export function placeProbabilitiesFromWin(winP: number[]): number[] {
  const out = winP.map((_, i) => {
    let boost = 0.0;
    for (let j = 0; j < winP.length; j++) {
      if (j === i) continue;
      boost += winP[j] * 0.35;
    }
    return clampf(winP[i] + boost * 0.5, 0.05, 0.75);
  });
  const sum = out.reduce((acc, v) => acc + v, 0);
  return out.map((v) => v / sum);
}

export function decimalOddsFromProb(p: number, bookmakerBonus: boolean): number {
  const clamped = clampf(p, 0.025, 0.9);
  let o = 1.0 / (clamped * 1.08);
  if (bookmakerBonus) o *= 1.08;
  return snap1(Math.max(1.1, o));
}

export function placeDecimalOddsFromProb(p: number, bookmakerBonus: boolean): number {
  const clamped = clampf(p, 0.025, 0.9);
  let o = 1.0 / (clamped * 1.08 * PLACE_EXTRA_OVERROUND);
  if (bookmakerBonus) o *= 1.08;
  return snap1(Math.max(1.1, o));
}

/** Ganzzahl-Auszahlung: Floor(stake * Quote). */
export function integerPayout(stake: number, decimalOdds: number): number {
  if (stake <= 0 || decimalOdds <= 0) return 0;
  return Math.max(0, Math.floor(stake * decimalOdds + 1e-4));
}

export interface BettingOdds {
  winProbs: number[];
  placeProbs: number[];
  winOdds: number[];
  placeOdds: number[];
  favoriteIdx: number;
}

export function computeBettingOdds(
  assels: Assel[],
  track: Track,
  run: RunMods,
  rng: Rng,
  houseMult = 1.0
): BettingOdds {
  const book = run.relicBookmakerMistake;
  const winProbs = winProbabilities(assels, track, run, rng);
  const placeProbs = placeProbabilitiesFromWin(winProbs);
  const winOdds: number[] = [];
  const placeOdds: number[] = [];
  let favoriteIdx = 0;
  const hm = Math.max(0, houseMult);
  for (let i = 0; i < assels.length; i++) {
    const p = winProbs[i];
    const outsider = p < 0.2 ? 1.0 + run.outsiderOddsBonus : 1.0;
    const raceRisk = 1.0 + run.currentRaceIndex * 0.04;
    winOdds.push(decimalOddsFromProb(p, book) * outsider * raceRisk * run.raceTempWinOddsMult * hm);
    if (p > winProbs[favoriteIdx]) favoriteIdx = i;
  }
  for (let j = 0; j < assels.length; j++) {
    placeOdds.push(placeDecimalOddsFromProb(placeProbs[j], book) * run.raceTempPlaceOddsMult * hm);
  }
  return { winProbs, placeProbs, winOdds, placeOdds, favoriteIdx };
}

export function winChanceBucketKey(p: number): string {
  if (p >= 0.38) return "RACE_COPY_CHANCE_FAVORITE";
  if (p >= 0.22) return "RACE_COPY_CHANCE_CONTENDER";
  if (p >= 0.12) return "RACE_COPY_CHANCE_OUTSIDER";
  return "RACE_COPY_CHANCE_LONGSHOT";
}

export function trackFitTierKey(fit: number): string {
  if (fit >= 4.2) return "RACE_COPY_FIT_STRONG";
  if (fit >= 3.4) return "RACE_COPY_FIT_OK";
  return "RACE_COPY_FIT_WEAK";
}
