import { UPGRADES } from "../data";
import type { Upgrade } from "../domain/types";
import { Rng } from "../engine/rng";
import { isConsumableUpgrade, isSupportedUpgrade } from "../engine/upgradeEffects";
import type { RunState } from "./runState";

const OFFER_COUNT = 3;
const RELIC_ROW_CHANCE = 0.45;

function shuffled<T>(items: readonly T[], rng: Rng): T[] {
  const out = items.slice();
  for (let i = out.length - 1; i > 0; i--) {
    const j = Math.floor(rng.next() * (i + 1));
    [out[i], out[j]] = [out[j], out[i]];
  }
  return out;
}

function availablePool(run: RunState): Upgrade[] {
  return UPGRADES.filter(
    (u) => isSupportedUpgrade(u) && (isConsumableUpgrade(u) || !run.boughtUpgradeIds.includes(u.id))
  );
}

/**
 * Deterministische Shop-Auswahl pro Rennstand (Port-Idee aus Godot RewardGenerator):
 * meist drei Upgrades, mit ~45% Chance ist ein Relikt dabei. Bereits gekaufte
 * dauerhafte Upgrades verschwinden aus dem Pool.
 */
export function shopOffersForRun(run: RunState): Upgrade[] {
  const rng = new Rng((Math.imul(run.seed >>> 0, 2654435761) ^ Math.imul(run.raceIndex + 1, 40503)) >>> 0);
  const pool = availablePool(run);
  const relics = shuffled(pool.filter((u) => u.isRelic), rng);
  const basics = shuffled(pool.filter((u) => !u.isRelic), rng);

  const out: Upgrade[] = [];
  if (rng.next() < RELIC_ROW_CHANCE && relics.length > 0) {
    out.push(...basics.slice(0, 2));
    out.push(relics[0]);
  } else {
    out.push(...basics.slice(0, OFFER_COUNT));
  }

  const rest = shuffled(pool.filter((u) => !out.includes(u)), rng);
  for (const u of rest) {
    if (out.length >= OFFER_COUNT) break;
    out.push(u);
  }
  return out.slice(0, OFFER_COUNT);
}

export function isOwned(run: RunState, upgrade: Upgrade): boolean {
  return !isConsumableUpgrade(upgrade) && run.boughtUpgradeIds.includes(upgrade.id);
}

export function canBuy(run: RunState, upgrade: Upgrade): boolean {
  if (run.budget < upgrade.cost) return false;
  if (isOwned(run, upgrade)) return false;
  return true;
}

export function buyUpgrade(run: RunState, upgrade: Upgrade): boolean {
  if (!canBuy(run, upgrade)) return false;
  run.budget -= upgrade.cost;
  if (isConsumableUpgrade(upgrade)) {
    if (upgrade.effectKind === "next_race_budget_plus") run.budget += upgrade.effectValue;
  } else {
    run.boughtUpgradeIds.push(upgrade.id);
  }
  return true;
}
