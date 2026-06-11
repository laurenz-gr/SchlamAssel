import { el } from "../dom";
import { shell } from "../layout";
import { asselAvatar } from "../components";
import { t } from "../../i18n";
import { field, currentTrack, buildMods } from "../../state/runState";
import { saveRun } from "../../state/persistence";
import { settle } from "../../state/settle";
import { RaceSim, TICK_SEC } from "../../engine/simulate";
import { raceSeed } from "../../engine/rng";
import { trackTile } from "../assets";
import type { AppCtx } from "../router";
import { menuScreen } from "./menu";
import { resultScreen } from "./result";

export function raceScreen(app: AppCtx): HTMLElement {
  const run = app.run;
  const race = app.race;
  if (!run || !race) return menuScreen(app);

  const assels = field();
  const track = currentTrack(run);
  const mods = buildMods(run);
  const sim = new RaceSim(assels, track, mods, run.playerAsselIndex, raceSeed(run.seed, run.raceIndex));

  const runners: HTMLElement[] = [];
  const lanes = assels.map((a, i) => {
    const runner = el("div", { class: "runner", style: { left: "0%" } }, [asselAvatar(a, 30)]);
    runners[i] = runner;
    return el("div", { class: "lane" + (i === run.playerAsselIndex ? " you" : "") }, [
      el("div", { class: "lane-label", text: t(a.nameKey) }),
      el("div", { class: "lane-track" }, [el("div", { class: "finish-line" }), runner])
    ]);
  });

  const callout = el("div", { class: "race-callout" });
  const countdown = el("div", { class: "countdown" });

  const board = el(
    "div",
    { class: "race-board", style: { backgroundImage: `url(${trackTile(track.surface)})` } },
    [...lanes, callout, countdown]
  );

  const reduceMotion = window.matchMedia("(prefers-reduced-motion: reduce)").matches;
  let timer: number | null = null;
  let calloutTimer: number | null = null;

  function showCallout(text: string): void {
    callout.textContent = text;
    callout.classList.add("show");
    if (calloutTimer != null) clearTimeout(calloutTimer);
    calloutTimer = window.setTimeout(() => callout.classList.remove("show"), 1100);
  }

  function updatePositions(progresses: number[]): void {
    for (let i = 0; i < progresses.length; i++) {
      const pct = Math.max(0, Math.min(100, progresses[i] * 100));
      runners[i].style.left = `${pct}%`;
    }
  }

  function finish(order: number[]): void {
    if (timer != null) clearInterval(timer);
    const bets = race!.bets;
    const s = settle(order, race!.odds, bets);
    run!.budget += s.net;
    run!.lastResult = {
      order,
      winPayout: s.winPayout,
      placePayout: s.placePayout,
      stakeTotal: s.stakeTotal,
      hadWin: bets.winStake > 0,
      hadPlace: bets.placeIdx != null && bets.placeStake > 0,
      winHit: s.winHit,
      placeHit: s.placeHit
    };
    lanes[order[0]]?.classList.add("winner");
    if (run!.budget <= 0) {
      run!.finished = true;
      run!.outcome = "bankrupt";
    }
    saveRun(run!);
    window.setTimeout(() => app.go(resultScreen), reduceMotion ? 500 : 900);
  }

  function tick(): void {
    const frame = sim.step();
    updatePositions(frame.progresses);
    if (frame.event) showCallout(t(frame.event.labelKey));
    if (frame.finished && frame.order) finish(frame.order);
  }

  function startTicking(): void {
    timer = window.setInterval(tick, TICK_SEC * 1000);
  }

  // Countdown 3-2-1-Los, dann Start.
  const seq = ["3", "2", "1", t("RACE_GO")];
  let ci = 0;
  function runCountdown(): void {
    if (ci >= seq.length) {
      countdown.classList.remove("show");
      startTicking();
      return;
    }
    countdown.textContent = seq[ci];
    countdown.classList.add("show");
    ci++;
    window.setTimeout(runCountdown, 600);
  }

  if (reduceMotion) {
    // Kein Countdown / keine Tick-Animation: direkt auswerten, Endstände zeigen.
    let frame = sim.step();
    let guard = 0;
    while (!frame.finished && guard < 100000) {
      frame = sim.step();
      guard++;
    }
    updatePositions(frame.progresses);
    if (frame.order) finish(frame.order);
  } else {
    window.setTimeout(runCountdown, 250);
  }

  return shell({
    title: `${t("LABEL_RACE")} ${run.raceIndex + 1}/${run.racesTotal}`,
    right: track.isBoss ? el("span", { class: "tag tag-fav", text: t("BOSS_TAG") }) : null,
    body: board
  });
}
