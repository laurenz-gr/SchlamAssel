import { integerPayout } from "../engine/odds";
import type { BettingOdds } from "../engine/odds";
import type { BetSelection } from "../ui/router";

/** Bezahlte Plätze bei 6 Startern (Top 3). */
export const PLACE_SPOTS = 3;

export interface Settlement {
  winHit: boolean;
  placeHit: boolean;
  winPayout: number;
  placePayout: number;
  stakeTotal: number;
  net: number;
}

export function settle(order: number[], odds: BettingOdds, bets: BetSelection): Settlement {
  const winHit = order[0] === bets.winIdx && bets.winStake > 0;
  const winPayout = winHit ? integerPayout(bets.winStake, odds.winOdds[bets.winIdx]) : 0;

  let placeHit = false;
  let placePayout = 0;
  if (bets.placeIdx != null && bets.placeStake > 0) {
    const pos = order.indexOf(bets.placeIdx);
    if (pos >= 0 && pos < PLACE_SPOTS) {
      placeHit = true;
      placePayout = integerPayout(bets.placeStake, odds.placeOdds[bets.placeIdx]);
    }
  }

  const stakeTotal = bets.winStake + (bets.placeIdx != null ? bets.placeStake : 0);
  return { winHit, placeHit, winPayout, placePayout, stakeTotal, net: winPayout + placePayout - stakeTotal };
}
