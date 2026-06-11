import type { RunMods, Upgrade } from "../domain/types";

/**
 * Effekte, die als Sofort-Effekt beim Kauf auf das Budget wirken (konsumierbar),
 * statt als dauerhafter Run-Modifikator zu zählen.
 */
export function isConsumableUpgrade(upgrade: Upgrade): boolean {
  return upgrade.effectKind === "next_race_budget_plus";
}

/** In Stufe 2 noch nicht unterstützte Effekte (z. B. zusätzlicher Trait-Slot). */
export function isSupportedUpgrade(upgrade: Upgrade): boolean {
  return upgrade.effectKind !== "extra_trait_slot";
}

/** Wendet die dauerhaften Effekte eines gekauften Upgrades auf die Run-Mods an. */
export function applyUpgradeToMods(mod: RunMods, upgrade: Upgrade): void {
  switch (upgrade.effectKind) {
    case "moisture_fit_pct":
      mod.moistureFitBonus += upgrade.effectValue;
      break;
    case "mid_race_sprint":
      mod.midRaceSprintBonus += upgrade.effectValue;
      break;
    case "outsider_odds_bonus":
      mod.outsiderOddsBonus += upgrade.effectValue;
      break;
    case "relic_fog_sprayer":
      mod.relicFogSprayer = true;
      break;
    case "relic_lucky_moss":
      mod.relicLuckyMoss = true;
      break;
    case "relic_bookmaker_mistake":
      mod.relicBookmakerMistake = true;
      break;
    case "relic_cork_training":
      mod.relicCorkTraining = true;
      break;
    case "next_race_budget_plus":
    case "extra_trait_slot":
      // konsumierbar bzw. (noch) nicht unterstützt -> kein dauerhafter Mod.
      break;
  }
}
