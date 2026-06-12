import type { RunMods, Upgrade } from "../domain/types";

/** Ein selbsterklärender Wirkungs-Chip für eine Shop-Karte / das Loadout. */
export interface UpgradeChip {
  labelKey: string;
  value?: string;
  tone: "good" | "bad" | "neutral";
}

function pct(value: number): string {
  return `+${Math.round(value * 100)}%`;
}

/** Tatsächliche Budget-Gutschrift inkl. namensbasierter Godot-Zusatzeffekte. */
export function budgetGain(upgrade: Upgrade): number {
  return upgrade.id === "relic_bait_forceps" ? upgrade.effectValue + 1 : upgrade.effectValue;
}

/**
 * Konkrete, sofort lesbare Wirkungs-Chips aus effectKind/effectValue
 * (plus namensbasierte Godot-Zusatzeffekte). Macht jeden Kauf transparent.
 */
export function upgradeChips(upgrade: Upgrade): UpgradeChip[] {
  const chips: UpgradeChip[] = [];
  switch (upgrade.effectKind) {
    case "moisture_fit_pct":
      chips.push({ labelKey: "SHOP_FX_MOISTURE", value: pct(upgrade.effectValue), tone: "good" });
      break;
    case "mid_race_sprint":
      chips.push({ labelKey: "SHOP_FX_SPRINT", value: pct(upgrade.effectValue), tone: "good" });
      break;
    case "outsider_odds_bonus":
      chips.push({ labelKey: "SHOP_FX_OUTSIDER", value: pct(upgrade.effectValue), tone: "good" });
      break;
    case "next_race_budget_plus":
      chips.push({ labelKey: "SHOP_FX_BUDGET", value: `+${budgetGain(upgrade)}`, tone: "good" });
      break;
    case "relic_fog_sprayer":
      chips.push({ labelKey: "SHOP_FX_FOG", tone: "good" });
      break;
    case "relic_lucky_moss":
      chips.push({ labelKey: "SHOP_FX_MOSS", tone: "good" });
      break;
    case "relic_bookmaker_mistake":
      chips.push({ labelKey: "SHOP_FX_BOOKMAKER", tone: "good" });
      break;
    case "relic_cork_training":
      chips.push({ labelKey: "SHOP_FX_CORK", tone: "good" });
      break;
    case "extra_trait_slot":
      break;
  }
  // Namensbasierte Zusatzwirkungen (faithful zu Godot run_state.apply_upgrade).
  if (upgrade.id === "relic_condensation_jar") chips.push({ labelKey: "SHOP_FX_WET_CLIMATE", tone: "neutral" });
  if (upgrade.id === "relic_illegal_heat_coil") chips.push({ labelKey: "SHOP_FX_PRESSURE", value: "+10", tone: "bad" });
  return chips;
}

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
