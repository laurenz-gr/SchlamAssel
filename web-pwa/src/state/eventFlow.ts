// Aufloesung der Pre-/Post-Race-Events auf den RunState + Erzeugung
// selbsterklaerender Effekt-Chips (aus Vorher/Nachher-Diff).
import { Rng } from "../engine/rng";
import {
  eventSeed,
  pickPreRaceEvent,
  pickPostRaceEvent,
  type EventDef
} from "../engine/events";
import { currentTrack } from "./runState";
import {
  addPressure,
  applyStartOfRaceBudgetBonus,
  pressureLevel,
  reducePressure,
  resetRaceTemporaryModifiers,
  type EventCardPayload,
  type EventChip,
  type RunState
} from "./runState";

const PRE_SALT = 0x10a1;
const POST_SALT = 0x20b2;

interface Snapshot {
  budget: number;
  pressureValue: number;
  nextRaceBudgetBonus: number;
  raceTempRewardBonus: number;
  raceTempPlayerSpeedBonus: number;
  raceTempPlayerCorneringBonus: number;
  raceTempWinOddsMult: number;
  raceTempPlaceOddsMult: number;
  raceTempEventChanceDelta: number;
  eventSpeedMod: number;
  climateType: string;
  climateRemaining: number;
  blackout: boolean;
}

function snapshot(run: RunState): Snapshot {
  return {
    budget: run.budget,
    pressureValue: run.pressureValue,
    nextRaceBudgetBonus: run.nextRaceBudgetBonus,
    raceTempRewardBonus: run.raceTempRewardBonus,
    raceTempPlayerSpeedBonus: run.raceTempPlayerSpeedBonus,
    raceTempPlayerCorneringBonus: run.raceTempPlayerCorneringBonus,
    raceTempWinOddsMult: run.raceTempWinOddsMult,
    raceTempPlaceOddsMult: run.raceTempPlaceOddsMult,
    raceTempEventChanceDelta: run.raceTempEventChanceDelta,
    eventSpeedMod: run.eventSpeedMod,
    climateType: run.climateType,
    climateRemaining: run.climateRemaining,
    blackout: run.raceTempRuleFlags.includes("rule_blackout")
  };
}

function signed(n: number): string {
  return `${n > 0 ? "+" : ""}${n}`;
}

function climateLabelKey(type: string): string {
  if (type === "wet") return "CLIMATE_WET";
  if (type === "dry") return "CLIMATE_DRY";
  return "CLIMATE_MIXED";
}

/** Leitet aus dem State-Diff verstaendliche Effekt-Chips ab. */
function diffChips(before: Snapshot, after: Snapshot): EventChip[] {
  const chips: EventChip[] = [];

  const budgetDelta = after.budget - before.budget;
  if (budgetDelta !== 0) {
    chips.push({ labelKey: "EVENT_FX_BUDGET", value: `${signed(budgetDelta)} T`, tone: budgetDelta > 0 ? "good" : "bad" });
  }

  const nextBudget = after.nextRaceBudgetBonus - before.nextRaceBudgetBonus;
  if (nextBudget > 0) {
    chips.push({ labelKey: "EVENT_FX_NEXT_BUDGET", value: `+${nextBudget} T`, tone: "good" });
  }

  const reward = after.raceTempRewardBonus - before.raceTempRewardBonus;
  if (reward > 0) {
    chips.push({ labelKey: "EVENT_FX_REWARD", value: `+${reward} T`, tone: "good" });
  }

  if (after.raceTempWinOddsMult > before.raceTempWinOddsMult + 1e-6) {
    const pct = Math.round((after.raceTempWinOddsMult / before.raceTempWinOddsMult - 1) * 100);
    chips.push({ labelKey: "EVENT_FX_WIN_ODDS", value: `+${pct} %`, tone: "good" });
  }
  if (after.raceTempPlaceOddsMult > before.raceTempPlaceOddsMult + 1e-6) {
    const pct = Math.round((after.raceTempPlaceOddsMult / before.raceTempPlaceOddsMult - 1) * 100);
    chips.push({ labelKey: "EVENT_FX_PLACE_ODDS", value: `+${pct} %`, tone: "good" });
  }

  if (after.raceTempPlayerSpeedBonus > before.raceTempPlayerSpeedBonus + 1e-6) {
    chips.push({ labelKey: "EVENT_FX_PLAYER_SPEED", tone: "good" });
  }
  if (after.raceTempPlayerCorneringBonus > before.raceTempPlayerCorneringBonus + 1e-6) {
    chips.push({ labelKey: "EVENT_FX_PLAYER_CORNER", tone: "good" });
  }
  if (after.eventSpeedMod > before.eventSpeedMod + 1e-6) {
    chips.push({ labelKey: "EVENT_FX_NEXT_SPEED", tone: "good" });
  }

  if (after.raceTempEventChanceDelta > before.raceTempEventChanceDelta + 1e-6 || (!before.blackout && after.blackout)) {
    chips.push({ labelKey: "EVENT_FX_MORE_EVENTS", tone: "neutral" });
  }

  const pressureDelta = after.pressureValue - before.pressureValue;
  if (pressureDelta !== 0) {
    chips.push({ labelKey: "EVENT_FX_PRESSURE", value: signed(pressureDelta), tone: pressureDelta > 0 ? "bad" : "good" });
  }

  if (after.climateType !== before.climateType || after.climateRemaining > before.climateRemaining) {
    chips.push({ labelKey: climateLabelKey(after.climateType), value: `(${after.climateRemaining})`, tone: "neutral" });
  }

  return chips;
}

export function applyPreRaceEvent(run: RunState, def: EventDef): void {
  switch (def.id) {
    case "pre_stable_tonic":
      run.raceTempPlayerSpeedBonus += 0.35;
      run.raceTempPlayerCorneringBonus += 0.25;
      break;
    case "pre_crowded_track":
      run.raceTempEventChanceDelta += 0.05;
      run.raceTempRewardBonus += 2;
      break;
    case "event_bookmaker_inspection":
      if (pressureLevel(run) >= 2) {
        run.budget = Math.max(0, run.budget - 2);
        reducePressure(run, 10);
      } else {
        addPressure(run, 5);
      }
      break;
    case "event_power_outage":
      if (!run.raceTempRuleFlags.includes("rule_blackout")) run.raceTempRuleFlags.push("rule_blackout");
      run.raceTempEventChanceDelta += 0.02;
      break;
    case "event_humidity_burst":
      run.climateType = "wet";
      run.climateRemaining = Math.max(run.climateRemaining, 2);
      run.raceTempPlayerSpeedBonus += 0.12;
      break;
    case "event_sponsor_dare":
      run.raceTempRewardBonus += 3;
      addPressure(run, 6);
      break;
    default:
      break;
  }
}

export function applyPostRaceEvent(run: RunState, def: EventDef, playerRank: number): void {
  switch (def.id) {
    case "post_sponsor_tip":
      run.budget += playerRank <= 3 ? 2 : 1;
      break;
    case "post_repair_costs":
      run.budget = Math.max(0, run.budget - (playerRank <= 3 ? 1 : 2));
      break;
    case "event_rival_sabotage":
      if (playerRank <= 2) {
        run.budget = Math.max(0, run.budget - 2);
        addPressure(run, 4);
      } else {
        addPressure(run, 7);
      }
      break;
    case "event_illegal_mod_deal":
      // "Schwarzmarkt-Mod": Tempo-Vorteil fuers naechste Rennen (persistenter
      // Kanal, damit der Effekt nicht sofort wieder zurueckgesetzt wird) + viel Druck.
      run.eventSpeedMod = Math.min(0.8, run.eventSpeedMod + 0.12);
      addPressure(run, 14);
      break;
    default:
      break;
  }
}

/** Loest das Pre-Race-Event genau einmal pro Renn-Index auf (idempotent). */
export function resolvePreRaceEvent(run: RunState): EventCardPayload {
  if (run.preEventResolvedFor === run.raceIndex && run.lastPreEvent) return run.lastPreEvent;

  resetRaceTemporaryModifiers(run);
  applyStartOfRaceBudgetBonus(run);

  const track = currentTrack(run);
  const rng = new Rng(eventSeed(run.seed, run.raceIndex, PRE_SALT));
  const def = pickPreRaceEvent(track, rng, run.climateType);

  const before = snapshot(run);
  applyPreRaceEvent(run, def);
  const chips = diffChips(before, snapshot(run));

  const payload: EventCardPayload = { id: def.id, titleKey: def.titleKey, descKey: def.descKey, chips };
  run.lastPreEvent = payload;
  run.preEventResolvedFor = run.raceIndex;
  return payload;
}

/** Loest das Post-Race-Event genau einmal pro Renn-Index auf (idempotent). playerRank ist 1-basiert. */
export function resolvePostRaceEvent(run: RunState, playerRank: number, isLastRace = false): EventCardPayload {
  if (run.postEventResolvedFor === run.raceIndex && run.lastPostEvent) return run.lastPostEvent;

  const track = currentTrack(run);
  const rng = new Rng(eventSeed(run.seed, run.raceIndex, POST_SALT));
  const def = pickPostRaceEvent(track, playerRank, rng, isLastRace);

  const before = snapshot(run);
  applyPostRaceEvent(run, def, playerRank);
  const chips = diffChips(before, snapshot(run));

  const payload: EventCardPayload = { id: def.id, titleKey: def.titleKey, descKey: def.descKey, chips };
  run.lastPostEvent = payload;
  run.postEventResolvedFor = run.raceIndex;
  return payload;
}
