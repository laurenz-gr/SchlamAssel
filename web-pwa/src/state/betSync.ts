import type { BetSelection } from "../ui/router";

/** Wett-Tipps mitziehen, wenn sie auf der bisherigen aktiven Assel lagen (Godot-Parität). */
export function syncBetPicksAfterRosterChange(
  bets: BetSelection,
  oldPlayerIdx: number,
  newPlayerIdx: number
): void {
  if (bets.winIdx === oldPlayerIdx) bets.winIdx = newPlayerIdx;
  if (bets.placeIdx === oldPlayerIdx) bets.placeIdx = newPlayerIdx;
}
