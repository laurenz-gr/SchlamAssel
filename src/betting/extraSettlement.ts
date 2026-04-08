/**
 * Parity helpers for Godot extra bets (Top-2, Underdog, Checkpoint, Event-Trigger).
 */

export type ExtraBetType = "top2" | "underdog" | "checkpoint" | "event_trigger";

export interface ExtraBetSettlementArgs {
  type: ExtraBetType;
  targetIndex: number;
  order: number[];
  favoriteIndex: number;
  checkpointLeader: number;
  midEventCount: number;
  stake: number;
  mult: number;
  riskPayoutBonus: boolean;
}

export function extraBetHit(args: ExtraBetSettlementArgs): boolean {
  const top2Slots = 2;
  switch (args.type) {
    case "top2": {
      const pos = args.order.indexOf(args.targetIndex);
      return pos >= 0 && pos < top2Slots;
    }
    case "underdog":
      return args.order.length > 0 && args.order[0] === args.targetIndex && args.targetIndex !== args.favoriteIndex;
    case "checkpoint":
      return args.targetIndex >= 0 && args.targetIndex === args.checkpointLeader;
    case "event_trigger":
      return args.midEventCount >= 2;
    default:
      return false;
  }
}

export function extraBetPayout(args: ExtraBetSettlementArgs): number {
  if (!extraBetHit(args) || args.stake <= 0) return 0;
  let m = args.mult;
  if (args.riskPayoutBonus) m += 0.3;
  return Math.floor(args.stake * m);
}
