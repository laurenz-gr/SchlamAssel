import type { RunState } from "../state/runState";
import type { BettingOdds } from "../engine/odds";

export interface BetSelection {
  winIdx: number;
  winStake: number;
  placeIdx: number | null;
  placeStake: number;
}

export interface RaceContext {
  odds: BettingOdds;
  bets: BetSelection;
}

export interface AppCtx {
  root: HTMLElement;
  run: RunState | null;
  race: RaceContext | null;
  go(screen: Screen): void;
}

export type Screen = (app: AppCtx) => HTMLElement;

export function createApp(root: HTMLElement): AppCtx {
  const ctx: AppCtx = {
    root,
    run: null,
    race: null,
    go(screen: Screen) {
      const view = screen(ctx);
      root.replaceChildren(view);
      root.scrollTop = 0;
      window.scrollTo(0, 0);
    }
  };
  return ctx;
}
