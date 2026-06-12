import { UPGRADES, upgradeById } from "../data";
import type { EffectKind, Upgrade } from "../domain/types";
import { Rng } from "../engine/rng";
import { isConsumableUpgrade, isSupportedUpgrade } from "../engine/upgradeEffects";
import { addPressure } from "./runState";
import type { RunState } from "./runState";

const OFFER_COUNT = 3;
const RELIC_ROW_CHANCE = 0.45;

/** Boolesche Relikt-Flags, die der Spieler bereits über gekaufte Upgrades aktiviert hat. */
function activeRelicEffects(run: RunState): Set<EffectKind> {
  const active = new Set<EffectKind>();
  for (const id of run.boughtUpgradeIds) {
    const u = upgradeById(id);
    if (u) active.add(u.effectKind);
  }
  return active;
}

/**
 * Ein Angebot ist nur sinnvoll, wenn der Kauf mechanisch etwas bewirkt.
 * - `relic_moss_compass` dupliziert `relic_lucky_moss` ohne Zusatzwirkung -> nie anbieten.
 * - Relikte mit namensbasierter Zusatzwirkung sind immer wirksam.
 * - Reine Boolean-Relikte sind ein No-Op, wenn ihr Flag schon aktiv ist.
 */
export function isMeaningfulOffer(run: RunState, upgrade: Upgrade): boolean {
  if (upgrade.id === "relic_moss_compass") return false;
  if (
    upgrade.id === "relic_condensation_jar" ||
    upgrade.id === "relic_illegal_heat_coil" ||
    upgrade.id === "relic_bait_forceps"
  ) {
    return true;
  }
  switch (upgrade.effectKind) {
    case "relic_fog_sprayer":
    case "relic_lucky_moss":
    case "relic_bookmaker_mistake":
    case "relic_cork_training":
      return !activeRelicEffects(run).has(upgrade.effectKind);
    default:
      return true;
  }
}

/** Namensbasierte Godot-Zusatzeffekte beim Kauf (faithful zu run_state.apply_upgrade). */
function applyPurchaseSideEffects(run: RunState, upgrade: Upgrade): void {
  switch (upgrade.id) {
    case "relic_condensation_jar":
      run.climateType = "wet";
      run.climateRemaining = Math.max(run.climateRemaining, 2);
      break;
    case "relic_illegal_heat_coil":
      addPressure(run, 10);
      break;
    case "relic_bait_forceps":
      run.budget += 1;
      break;
  }
}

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
    (u) =>
      isSupportedUpgrade(u) &&
      (isConsumableUpgrade(u) || !run.boughtUpgradeIds.includes(u.id)) &&
      isMeaningfulOffer(run, u)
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
  applyPurchaseSideEffects(run, upgrade);
  return true;
}
