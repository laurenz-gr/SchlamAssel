export type Surface = "moss" | "bark" | "gravel" | "cardboard" | "lamp_arena";

export interface Trait {
  key: string;
  nameKey: string;
  descKey: string;
  rarity: number;
  color: string;
  moistureScoreBonus: number;
  mossAffinityBonus: number;
  barkAffinityBonus: number;
  gravelAffinityBonus: number;
  corneringBonus: number;
  hazardResist: number;
  heatPenaltyMult: number;
  narrowTrackBonus: number;
  packProximityBonus: number;
  foodEventBonus: number;
}

export interface Assel {
  id: string;
  nameKey: string;
  styleKey: string;
  descKey: string;
  baseSpeed: number;
  acceleration: number;
  stamina: number;
  cornering: number;
  moistureAffinity: number;
  surfaceAffinityMoss: number;
  surfaceAffinityBark: number;
  surfaceAffinityGravel: number;
  weight: number;
  rarity: number;
  traits: string[];
  color: string;
}

export type EffectKind =
  | "moisture_fit_pct"
  | "next_race_budget_plus"
  | "mid_race_sprint"
  | "outsider_odds_bonus"
  | "extra_trait_slot"
  | "relic_fog_sprayer"
  | "relic_lucky_moss"
  | "relic_bookmaker_mistake"
  | "relic_cork_training";

export interface Upgrade {
  id: string;
  nameKey: string;
  descKey: string;
  isRelic: boolean;
  effectKind: EffectKind;
  effectValue: number;
  cost: number;
  color: string;
}

export interface Track {
  id: string;
  nameKey: string;
  descKey: string;
  length: number;
  surface: Surface;
  humidity: number;
  temperature: number;
  turnCount: number;
  hazards: number;
  eventChance: number;
  visualTheme: string;
  isBoss: boolean;
}

/**
 * Lauf-Modifikatoren, die Odds- und Sim-Logik lesen (Port aus Godot `RunState`).
 * In Stufe 1 sind die meisten neutral (0/false); Training + Boss-Phasen sind aktiv.
 */
export interface RunMods {
  playerAsselIndex: number;
  currentRaceIndex: number;

  moistureFitBonus: number;
  playerTrainingSpeed: number;
  playerTrainingAcceleration: number;
  playerTrainingStamina: number;
  playerTrainingCornering: number;

  raceTempPlayerSpeedBonus: number;
  raceTempPlayerCorneringBonus: number;
  eventSpeedMod: number;
  eventAccelerationMod: number;
  eventStaminaMod: number;
  eventCorneringMod: number;
  eventMoistureMod: number;

  relicFogSprayer: boolean;
  relicCorkTraining: boolean;
  relicLuckyMoss: boolean;
  relicBookmakerMistake: boolean;

  midRaceSprintBonus: number;
  outsiderOddsBonus: number;
  raceTempWinOddsMult: number;
  raceTempPlaceOddsMult: number;
  raceTempEventChanceDelta: number;
  varianceScale: number;
  specialRuleFlags: string[];
  activeTrackMods: string[];

  lastWinProb: number;
}

export function neutralMods(playerAsselIndex: number, currentRaceIndex: number): RunMods {
  return {
    playerAsselIndex,
    currentRaceIndex,
    moistureFitBonus: 0,
    playerTrainingSpeed: 0,
    playerTrainingAcceleration: 0,
    playerTrainingStamina: 0,
    playerTrainingCornering: 0,
    raceTempPlayerSpeedBonus: 0,
    raceTempPlayerCorneringBonus: 0,
    eventSpeedMod: 0,
    eventAccelerationMod: 0,
    eventStaminaMod: 0,
    eventCorneringMod: 0,
    eventMoistureMod: 0,
    relicFogSprayer: false,
    relicCorkTraining: false,
    relicLuckyMoss: false,
    relicBookmakerMistake: false,
    midRaceSprintBonus: 0,
    outsiderOddsBonus: 0,
    raceTempWinOddsMult: 1,
    raceTempPlaceOddsMult: 1,
    raceTempEventChanceDelta: 0,
    varianceScale: 1,
    specialRuleFlags: [],
    activeTrackMods: [],
    lastWinProb: 0
  };
}
