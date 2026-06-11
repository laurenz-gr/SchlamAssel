// Port von godot/scripts/managers/run_event_system.gd (faithful_core:
// ohne unlock-gated Events). Reine Auswahl-/Gewichtungslogik, deterministisch.
import type { Track } from "../domain/types";
import type { ClimateType } from "../state/runState";
import { Rng } from "./rng";

export interface EventDef {
  id: string;
  titleKey: string;
  descKey: string;
  weight: number;
  /** Wirkt nur aufs naechste Rennen -> im letzten Rennen sinnlos, daher dort ausgeschlossen. */
  nextRaceOnly?: boolean;
}

export const PRE_RACE_EVENTS: readonly EventDef[] = [
  { id: "pre_stable_tonic", titleKey: "EVENT_PRE_STABLE_TONIC_TITLE", descKey: "EVENT_PRE_STABLE_TONIC_DESC", weight: 1.2 },
  { id: "pre_crowded_track", titleKey: "EVENT_PRE_CROWDED_TRACK_TITLE", descKey: "EVENT_PRE_CROWDED_TRACK_DESC", weight: 1.0 },
  { id: "event_bookmaker_inspection", titleKey: "EVENT_BOOKMAKER_INSPECTION_TITLE", descKey: "EVENT_BOOKMAKER_INSPECTION_DESC", weight: 0.75 },
  { id: "event_power_outage", titleKey: "EVENT_POWER_OUTAGE_TITLE", descKey: "EVENT_POWER_OUTAGE_DESC", weight: 0.7 },
  { id: "event_humidity_burst", titleKey: "EVENT_HUMIDITY_BURST_TITLE", descKey: "EVENT_HUMIDITY_BURST_DESC", weight: 0.9 },
  { id: "event_sponsor_dare", titleKey: "EVENT_SPONSOR_DARE_TITLE", descKey: "EVENT_SPONSOR_DARE_DESC", weight: 0.65 }
];

// feeder_spill ist weggelassen: sein Kerneffekt sind active_track_mods (in
// faithful_core ausgeklammert), der Rest waere ein No-Op.
export const POST_RACE_EVENTS: readonly EventDef[] = [
  { id: "post_sponsor_tip", titleKey: "EVENT_POST_SPONSOR_TIP_TITLE", descKey: "EVENT_POST_SPONSOR_TIP_DESC", weight: 1.0 },
  { id: "post_repair_costs", titleKey: "EVENT_POST_REPAIR_COSTS_TITLE", descKey: "EVENT_POST_REPAIR_COSTS_DESC", weight: 0.9 },
  { id: "event_rival_sabotage", titleKey: "EVENT_RIVAL_SABOTAGE_TITLE", descKey: "EVENT_RIVAL_SABOTAGE_DESC", weight: 0.6 },
  { id: "event_illegal_mod_deal", titleKey: "EVENT_ILLEGAL_MOD_DEAL_TITLE", descKey: "EVENT_ILLEGAL_MOD_DEAL_DESC", weight: 0.45, nextRaceOnly: true }
];

/** Abgeleiteter Seed pro Renn-Index (reproduzierbar, reihenfolge-unabhängig). */
export function eventSeed(runSeed: number, raceIndex: number, salt: number): number {
  return (Math.imul(runSeed >>> 0, 2654435761) ^ Math.imul(raceIndex + 1, 0x9e3779b1) ^ salt) >>> 0;
}

function weightedPick(pool: { def: EventDef; weight: number }[], rng: Rng): EventDef {
  let total = 0;
  for (const entry of pool) total += Math.max(0.01, entry.weight);
  let roll = rng.next() * total;
  for (const entry of pool) {
    roll -= Math.max(0.01, entry.weight);
    if (roll <= 0) return entry.def;
  }
  return pool[pool.length - 1].def;
}

export function pickPreRaceEvent(track: Track | null, rng: Rng, climate: ClimateType): EventDef {
  const pool = PRE_RACE_EVENTS.map((def) => {
    let weight = def.weight;
    if (track && track.temperature > 0.62 && def.id === "pre_stable_tonic") weight += 0.3;
    if (track && track.eventChance > 0.18 && def.id === "pre_crowded_track") weight += 0.35;
    if (climate === "wet" && def.id === "event_humidity_burst") weight += 0.28;
    if (climate === "dry" && def.id === "event_power_outage") weight += 0.22;
    if (climate === "mixed" && def.id === "event_sponsor_dare") weight += 0.12;
    return { def, weight: Math.max(0.01, weight) };
  });
  return weightedPick(pool, rng);
}

export function pickPostRaceEvent(track: Track | null, _playerRank: number, rng: Rng, isLastRace = false): EventDef {
  const pool = POST_RACE_EVENTS
    .filter((def) => !(isLastRace && def.nextRaceOnly))
    .map((def) => {
      let weight = def.weight;
      if (def.id === "post_repair_costs" && track && track.hazards >= 3) weight += 0.5;
      return { def, weight: Math.max(0.01, weight) };
    });
  return weightedPick(pool, rng);
}
