import { ASSELS, standardTracks, bossTrack, trackById } from "../data";
import type { Assel, Track, RunMods } from "../domain/types";
import { neutralMods } from "../domain/types";
import { generateRaceOffers } from "../engine/offers";
import { Rng } from "../engine/rng";
import type { RaceOffer } from "../engine/offers";

export const START_BUDGET = 12;
export const RACES_TOTAL = 3;

export interface Training {
  speed: number;
  acceleration: number;
  stamina: number;
  cornering: number;
}

export interface LastResult {
  order: number[];
  winPayout: number;
  placePayout: number;
  stakeTotal: number;
  hadWin: boolean;
  hadPlace: boolean;
  winHit: boolean;
  placeHit: boolean;
}

export interface RunState {
  version: 1;
  seed: number;
  raceIndex: number;
  racesTotal: number;
  budget: number;
  playerAsselIndex: number;
  training: Training;
  trackIds: string[];
  boughtUpgradeIds: string[];
  lastResult: LastResult | null;
  finished: boolean;
  outcome: "win" | "bankrupt" | null;
}

/** Das Feld ist immer die volle Assel-Liste in fester Reihenfolge. */
export function field(): Assel[] {
  return ASSELS;
}

function pickTrackIds(seed: number): string[] {
  const rng = new Rng((seed >>> 0) ^ 0x9e3779b9);
  const pool = standardTracks.slice();
  const ids: string[] = [];
  for (let r = 0; r < RACES_TOTAL - 1; r++) {
    if (pool.length === 0) pool.push(...standardTracks);
    const idx = Math.floor(rng.next() * pool.length);
    ids.push(pool.splice(idx, 1)[0].id);
  }
  ids.push((bossTrack ?? standardTracks[standardTracks.length - 1]).id);
  return ids;
}

export function createRun(playerAsselIndex: number, seed = Date.now()): RunState {
  return {
    version: 1,
    seed: seed >>> 0,
    raceIndex: 0,
    racesTotal: RACES_TOTAL,
    budget: START_BUDGET,
    playerAsselIndex,
    training: { speed: 0, acceleration: 0, stamina: 0, cornering: 0 },
    trackIds: pickTrackIds(seed),
    boughtUpgradeIds: [],
    lastResult: null,
    finished: false,
    outcome: null
  };
}

export function currentTrack(run: RunState): Track {
  const id = run.trackIds[run.raceIndex] ?? run.trackIds[run.trackIds.length - 1];
  return trackById(id) ?? standardTracks[0];
}

export function raceOffersForRun(run: RunState): RaceOffer[] {
  return generateRaceOffers(run.seed, run.raceIndex, run.racesTotal, standardTracks, bossTrack);
}

export function selectRaceOffer(run: RunState, offer: RaceOffer): void {
  run.trackIds[run.raceIndex] = offer.trackId;
  run.budget += offer.budgetBonus;
  run.lastResult = null;
}

export function buildMods(run: RunState): RunMods {
  const mods = neutralMods(run.playerAsselIndex, run.raceIndex);
  mods.playerTrainingSpeed = run.training.speed;
  mods.playerTrainingAcceleration = run.training.acceleration;
  mods.playerTrainingStamina = run.training.stamina;
  mods.playerTrainingCornering = run.training.cornering;
  if (currentTrack(run).isBoss) mods.specialRuleFlags.push("rule_boss_phases");
  return mods;
}

export function isLastRace(run: RunState): boolean {
  return run.raceIndex >= run.racesTotal - 1;
}
