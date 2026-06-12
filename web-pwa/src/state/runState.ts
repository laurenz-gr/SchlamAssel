import { ASSELS, standardTracks, bossTrack, trackById, upgradeById } from "../data";
import type { Assel, Track, RunMods } from "../domain/types";
import { neutralMods } from "../domain/types";
import { generateRaceOffers } from "../engine/offers";
import { applyUpgradeToMods } from "../engine/upgradeEffects";
import { Rng } from "../engine/rng";
import type { RaceOffer } from "../engine/offers";
import { emptyTraining } from "./stableTraining";

export const START_BUDGET = 12;
export const RACES_TOTAL = 3;
/** Anzahl Asseln im Spieler-Stall zu Run-Start. */
export const START_TEAM_SIZE = 3;
export const PRESSURE_MAX = 100;
export const BROKE_STIPEND = 3;

/** Druckaenderung je Renn-Risiko (sicheres Meeting beruhigt, riskantes heizt auf). */
export const OFFER_PRESSURE: Record<string, number> = {
  safe: -8,
  balanced: 0,
  risky: 6,
  boss: 6
};

export type ClimateType = "wet" | "dry" | "mixed";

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
  rewardBonus: number;
  eventCount?: number;
  hadWin: boolean;
  hadPlace: boolean;
  winHit: boolean;
  placeHit: boolean;
}

/** Ein selbsterklärender Effekt-Chip für die Event-Karte (sprachneutraler Wert + Tonfall). */
export interface EventChip {
  labelKey: string;
  value?: string;
  tone: "good" | "bad" | "neutral";
}

export interface EventCardPayload {
  id: string;
  titleKey: string;
  descKey: string;
  chips: EventChip[];
}

export interface RunState {
  version: 2;
  seed: number;
  raceIndex: number;
  racesTotal: number;
  budget: number;
  /** Aktive Assel für dieses Rennen (Einsatz). */
  playerAsselIndex: number;
  /** Indizes der Asseln im Spieler-Stall (Subset von ASSELS). */
  ownedAsselIndexes: number[];
  /** Trainingswerte pro Assel-Index (nur Stall-Asseln relevant). */
  asselTraining: Record<string, Training>;
  /** Assel, die zuletzt ein Rennen gefahren hat (Trainings-Screen). */
  lastRaceAsselIndex: number;
  trackIds: string[];
  boughtUpgradeIds: string[];
  lastResult: LastResult | null;
  finished: boolean;
  outcome: "win" | "bankrupt" | null;

  // Druck & Klima (Run-weit)
  pressureValue: number;
  climateType: ClimateType;
  climateRemaining: number;

  // Sofort-/Folge-Modifikatoren
  nextRaceBudgetBonus: number;
  eventSpeedMod: number;
  eventAccelerationMod: number;
  eventStaminaMod: number;
  eventCorneringMod: number;
  eventMoistureMod: number;

  // Race-Temp (wird pro Rennen zurückgesetzt)
  raceTempPlayerSpeedBonus: number;
  raceTempPlayerCorneringBonus: number;
  raceTempWinOddsMult: number;
  raceTempPlaceOddsMult: number;
  raceTempEventChanceDelta: number;
  raceTempRewardBonus: number;
  raceTempRuleFlags: string[];

  // Event-Karten + Idempotenz-Marker
  preEventResolvedFor: number;
  postEventResolvedFor: number;
  lastPreEvent: EventCardPayload | null;
  lastPostEvent: EventCardPayload | null;

  brokeStipendUsed: boolean;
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

function rollClimate(seed: number): ClimateType {
  const r = new Rng((seed >>> 0) ^ 0x27d4eb2f).next();
  if (r < 0.4) return "wet";
  if (r < 0.8) return "dry";
  return "mixed";
}

export function createRun(ownedAsselIndexes: number[], activeAsselIndex: number, seed = Date.now()): RunState {
  const owned = [...new Set(ownedAsselIndexes)].sort((a, b) => a - b);
  const active = owned.includes(activeAsselIndex) ? activeAsselIndex : owned[0] ?? 0;
  const asselTraining: Record<string, Training> = {};
  for (const idx of owned) asselTraining[String(idx)] = emptyTraining();

  return {
    version: 2,
    seed: seed >>> 0,
    raceIndex: 0,
    racesTotal: RACES_TOTAL,
    budget: START_BUDGET,
    playerAsselIndex: active,
    ownedAsselIndexes: owned,
    asselTraining,
    lastRaceAsselIndex: active,
    trackIds: pickTrackIds(seed),
    boughtUpgradeIds: [],
    lastResult: null,
    finished: false,
    outcome: null,
    pressureValue: 0,
    climateType: rollClimate(seed),
    climateRemaining: 3,
    nextRaceBudgetBonus: 0,
    eventSpeedMod: 0,
    eventAccelerationMod: 0,
    eventStaminaMod: 0,
    eventCorneringMod: 0,
    eventMoistureMod: 0,
    raceTempPlayerSpeedBonus: 0,
    raceTempPlayerCorneringBonus: 0,
    raceTempWinOddsMult: 1,
    raceTempPlaceOddsMult: 1,
    raceTempEventChanceDelta: 0,
    raceTempRewardBonus: 0,
    raceTempRuleFlags: [],
    preEventResolvedFor: -1,
    postEventResolvedFor: -1,
    lastPreEvent: null,
    lastPostEvent: null,
    brokeStipendUsed: false
  };
}

/** Trainingswerte einer Stall-Assel (legt fehlende Keys an). */
export function trainingFor(run: RunState, asselIndex: number): Training {
  const key = String(asselIndex);
  if (!run.asselTraining[key]) run.asselTraining[key] = emptyTraining();
  return run.asselTraining[key];
}

/** Asseln im Spieler-Stall als Datenobjekte. */
export function ownedAssels(run: RunState): Assel[] {
  return run.ownedAsselIndexes.map((i) => ASSELS[i]).filter((a): a is Assel => a != null);
}

/** Aktive Assel wechseln (nur Stall-Asseln erlaubt). */
export function setActiveAssel(run: RunState, asselIndex: number): boolean {
  if (!run.ownedAsselIndexes.includes(asselIndex)) return false;
  run.playerAsselIndex = asselIndex;
  return true;
}

/** Ergänzt fehlende Felder bei älteren Spielständen (v1 → v2 Migration). */
export function withRunDefaults(raw: RunState & { training?: Training; version?: number }): RunState {
  const playerIdx = raw.playerAsselIndex ?? 0;
  const seed = raw.seed ?? Date.now();
  const base = createRun([playerIdx], playerIdx, seed);

  const merged = { ...base, ...raw, version: 2 as const };

  if (!raw.ownedAsselIndexes?.length) {
    merged.ownedAsselIndexes = [playerIdx];
  }
  if (!raw.asselTraining || Object.keys(raw.asselTraining).length === 0) {
    merged.asselTraining = { ...base.asselTraining };
    if (raw.training) {
      merged.asselTraining[String(playerIdx)] = { ...raw.training };
    }
  }
  for (const idx of merged.ownedAsselIndexes) {
    const key = String(idx);
    if (!merged.asselTraining[key]) merged.asselTraining[key] = emptyTraining();
  }
  if (merged.lastRaceAsselIndex == null || !merged.ownedAsselIndexes.includes(merged.lastRaceAsselIndex)) {
    merged.lastRaceAsselIndex = merged.playerAsselIndex;
  }

  return merged;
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
  const pressureDelta = OFFER_PRESSURE[offer.risk] ?? 0;
  if (pressureDelta !== 0) addPressure(run, pressureDelta);
}

/** Einmaliger Notgroschen, falls das Budget auf 0 faellt (Port aus Godot). */
export function grantBrokeStipendIfNeeded(run: RunState): number {
  if (run.budget > 0 || run.brokeStipendUsed) return 0;
  run.brokeStipendUsed = true;
  run.budget += BROKE_STIPEND;
  return BROKE_STIPEND;
}

export function buildMods(run: RunState): RunMods {
  const mods = neutralMods(run.playerAsselIndex, run.raceIndex);
  const training = trainingFor(run, run.playerAsselIndex);
  mods.playerTrainingSpeed = training.speed;
  mods.playerTrainingAcceleration = training.acceleration;
  mods.playerTrainingStamina = training.stamina;
  mods.playerTrainingCornering = training.cornering;
  for (const id of run.boughtUpgradeIds) {
    const upgrade = upgradeById(id);
    if (upgrade) applyUpgradeToMods(mods, upgrade);
  }
  // Folge-Effekte aus dem letzten Rennen (Aftereffects)
  mods.eventSpeedMod += run.eventSpeedMod;
  mods.eventAccelerationMod += run.eventAccelerationMod;
  mods.eventStaminaMod += run.eventStaminaMod;
  mods.eventCorneringMod += run.eventCorneringMod;
  mods.eventMoistureMod += run.eventMoistureMod;
  // Race-Temp (aus dem aktuellen Pre-Race-Event)
  mods.raceTempPlayerSpeedBonus += run.raceTempPlayerSpeedBonus;
  mods.raceTempPlayerCorneringBonus += run.raceTempPlayerCorneringBonus;
  mods.raceTempWinOddsMult *= run.raceTempWinOddsMult;
  mods.raceTempPlaceOddsMult *= run.raceTempPlaceOddsMult;
  mods.raceTempEventChanceDelta += run.raceTempEventChanceDelta;
  mods.varianceScale = raceVarianceScale(run);
  for (const flag of run.raceTempRuleFlags) {
    if (!mods.specialRuleFlags.includes(flag)) mods.specialRuleFlags.push(flag);
  }
  if (currentTrack(run).isBoss) mods.specialRuleFlags.push("rule_boss_phases");
  return mods;
}

export function isLastRace(run: RunState): boolean {
  return run.raceIndex >= run.racesTotal - 1;
}

// --- Druck (pressure) ---

export function pressureLevel(run: RunState): number {
  if (run.pressureValue >= 80) return 3;
  if (run.pressureValue >= 55) return 2;
  if (run.pressureValue >= 30) return 1;
  return 0;
}

export function addPressure(run: RunState, amount: number): void {
  run.pressureValue = Math.max(0, Math.min(PRESSURE_MAX, run.pressureValue + amount));
}

export function reducePressure(run: RunState, amount: number): void {
  addPressure(run, -amount);
}

/** Renn-Varianz steigt mit Renn-Index und Druckstufe (Port aus Godot). */
export function raceVarianceScale(run: RunState): number {
  const pressureBonus = pressureLevel(run) * 0.06;
  if (run.raceIndex <= 0) return 0.85 + pressureBonus;
  if (run.raceIndex === 1) return 1.0 + pressureBonus;
  return 1.2 + pressureBonus;
}

// --- Race-Temp & Folge-Effekte ---

export function resetRaceTemporaryModifiers(run: RunState): void {
  run.raceTempPlayerSpeedBonus = 0;
  run.raceTempPlayerCorneringBonus = 0;
  run.raceTempWinOddsMult = 1;
  run.raceTempPlaceOddsMult = 1;
  run.raceTempEventChanceDelta = 0;
  run.raceTempRewardBonus = 0;
  run.raceTempRuleFlags = [];
}

/** Bucht den Startgeld-Bonus fürs aktuelle Rennen ins Budget (einmalig). */
export function applyStartOfRaceBudgetBonus(run: RunState): number {
  if (run.nextRaceBudgetBonus <= 0) return 0;
  const granted = run.nextRaceBudgetBonus;
  run.budget += granted;
  run.nextRaceBudgetBonus = 0;
  return granted;
}

/** Mid-Race-Event-Arten erzeugen geklemmte Folge-Mods fürs nächste Rennen. */
export function applyRaceAftereffects(run: RunState, eventKinds: readonly string[]): void {
  let heat = 0;
  let gravel = 0;
  let food = 0;
  let pack = 0;
  let drop = 0;
  for (const ev of eventKinds) {
    if (ev === "heat") heat += 1;
    else if (ev === "gravel") gravel += 1;
    else if (ev === "food") food += 1;
    else if (ev === "pack") pack += 1;
    else if (ev === "drop") drop += 1;
  }
  run.eventSpeedMod += food * 0.08;
  run.eventStaminaMod += food * 0.12;
  run.eventAccelerationMod += pack * 0.08;
  run.eventCorneringMod -= gravel * 0.1;
  run.eventSpeedMod -= heat * 0.08;
  run.eventMoistureMod += drop * 0.04;
  run.eventMoistureMod -= heat * 0.03;

  const clamp = (x: number, lo: number, hi: number) => Math.max(lo, Math.min(hi, x));
  run.eventSpeedMod = clamp(run.eventSpeedMod, -0.5, 0.8);
  run.eventAccelerationMod = clamp(run.eventAccelerationMod, -0.4, 0.7);
  run.eventStaminaMod = clamp(run.eventStaminaMod, -0.4, 0.9);
  run.eventCorneringMod = clamp(run.eventCorneringMod, -0.8, 0.6);
  run.eventMoistureMod = clamp(run.eventMoistureMod, -0.25, 0.3);
}

/** Klima-Streak nach dem Shop weiterzählen; bei Ablauf neu würfeln (deterministisch). */
export function advanceClimate(run: RunState): void {
  run.climateRemaining -= 1;
  if (run.climateRemaining <= 0) {
    const r = new Rng(
      (raceVarianceSeed(run.seed, run.raceIndex) ^ 0x68e31da4) >>> 0
    ).next();
    run.climateType = r < 0.4 ? "wet" : r < 0.8 ? "dry" : "mixed";
    run.climateRemaining = 3;
  }
}

function raceVarianceSeed(seed: number, raceIndex: number): number {
  return (Math.imul(seed >>> 0, 2246822519) ^ Math.imul(raceIndex + 7, 3266489917)) >>> 0;
}
