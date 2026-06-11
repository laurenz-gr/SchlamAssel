import type { RunState } from "./runState";

export interface Upgrade {
  id: string;
  titleKey: string;
  descKey: string;
  price: number;
  apply: (run: RunState) => void;
}

/** Stufe 1: vier feste Upgrades (Training für die eigene Assel + Budget). */
export const UPGRADES: Upgrade[] = [
  {
    id: "line",
    titleKey: "SHOP_LINE_TITLE",
    descKey: "SHOP_LINE_DESC",
    price: 3,
    apply: (run) => {
      run.training.cornering += 0.45;
    }
  },
  {
    id: "tempo",
    titleKey: "SHOP_TEMPO_TITLE",
    descKey: "SHOP_TEMPO_DESC",
    price: 3,
    apply: (run) => {
      run.training.speed += 0.35;
    }
  },
  {
    id: "bank",
    titleKey: "SHOP_BANK_TITLE",
    descKey: "SHOP_BANK_DESC",
    price: 3,
    apply: (run) => {
      run.budget += 2;
    }
  },
  {
    id: "stam",
    titleKey: "SHOP_STAM_TITLE",
    descKey: "SHOP_STAM_DESC",
    price: 3,
    apply: (run) => {
      run.training.stamina += 0.4;
    }
  }
];
