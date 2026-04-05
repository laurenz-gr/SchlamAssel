export type BetKind = "win" | "place";

export interface Bet {
  kind: BetKind;
  participantId: string;
  stake: number;
  oddsAtPlacement: number;
}

export interface BetResult {
  bet: Bet;
  won: boolean;
  payout: number;
}

function placeSlots(participantCount: number): number {
  return participantCount >= 5 ? 3 : 2;
}

export function settleBets(
  bets: Bet[],
  finalOrder: string[],
): { totalPayout: number; results: BetResult[] } {
  const results: BetResult[] = [];
  let totalPayout = 0;
  const top = placeSlots(finalOrder.length);

  for (const bet of bets) {
    const idx = finalOrder.indexOf(bet.participantId);
    let won = false;
    if (bet.kind === "win") {
      won = idx === 0;
    } else {
      won = idx >= 0 && idx < top;
    }
    const payout = won ? bet.stake * bet.oddsAtPlacement : 0;
    totalPayout += payout;
    results.push({ bet, won, payout });
  }

  return { totalPayout, results };
}
