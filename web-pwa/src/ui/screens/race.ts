import { el } from "../dom";
import { shell } from "../layout";
import { asselAvatar } from "../components";
import { t } from "../../i18n";
import { field, currentTrack, buildMods, applyRaceAftereffects, grantBrokeStipendIfNeeded, isLastRace } from "../../state/runState";
import { resolvePostRaceEvent } from "../../state/eventFlow";
import { saveRun } from "../../state/persistence";
import { settle } from "../../state/settle";
import { RaceSim, TICK_SEC } from "../../engine/simulate";
import type { EventKind } from "../../engine/simulate";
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
  const rankBadges: HTMLElement[] = [];
  const lanes = assels.map((a, i) => {
    const runner = el("div", { class: "runner runner-running", style: { left: "0%" } }, [asselAvatar(a, 30)]);
    runners[i] = runner;
    const rank = el("div", { class: "lane-rank", text: "–" });
    rankBadges[i] = rank;
    return el("div", { class: "lane" + (i === run.playerAsselIndex ? " you" : "") }, [
      el("div", { class: "lane-head" }, [rank, el("div", { class: "lane-label", text: t(a.nameKey) })]),
      el("div", { class: "lane-track" }, [el("div", { class: "finish-line" }), runner])
    ]);
  });

  const callout = el("div", { class: "race-callout" });
  const countdown = el("div", { class: "countdown" });
  const endspurt = el("div", { class: "endspurt-banner", text: t("RACE_ENDSPURT") });
  const finishBurst = el("div", { class: "finish-burst", text: t("RACE_FINISH") });
  const crowd = el(
    "div",
    { class: "race-crowd", "aria-hidden": "true" },
    Array.from({ length: 14 }, () => el("span", { text: "●" }))
  );
  // Reservierte Kopf-Buehne: Crowd + Mid-Race-Callout liegen hier, nie ueber den Lanes.
  const stage = el("div", { class: "race-stage" }, [crowd, callout]);

  const board = el(
    "div",
    { class: "race-board", style: { backgroundImage: `url(${trackTile(track.surface)})` } },
    [stage, ...lanes, endspurt, finishBurst, countdown]
  );

  const reduceMotion = window.matchMedia("(prefers-reduced-motion: reduce)").matches;
  let timer: number | null = null;
  let calloutTimer: number | null = null;
  let endspurtShown = false;
  const eventKinds: EventKind[] = [];

  function showCallout(text: string): void {
    callout.textContent = text;
    callout.classList.add("show");
    cheerCrowd();
    if (calloutTimer != null) clearTimeout(calloutTimer);
    calloutTimer = window.setTimeout(() => callout.classList.remove("show"), 1100);
  }

  function cheerCrowd(): void {
    crowd.classList.remove("cheer");
    // Restart the animation even when events happen close together.
    void crowd.offsetWidth;
    crowd.classList.add("cheer");
    window.setTimeout(() => crowd.classList.remove("cheer"), 650);
  }

  function flashLanes(boosted: number[], slowed: number[]): void {
    for (const i of boosted) {
      pulseLane(i, "lane-boost");
      bubbleRunner(i, "boost");
    }
    for (const i of slowed) {
      pulseLane(i, "lane-slow");
      bubbleRunner(i, "slow");
    }
  }

  function pulseLane(i: number, cls: string): void {
    const lane = lanes[i];
    if (!lane) return;
    lane.classList.add(cls);
    window.setTimeout(() => lane.classList.remove(cls), 700);
  }

  function bubbleRunner(i: number, kind: "boost" | "slow"): void {
    const runner = runners[i];
    if (!runner) return;
    const bubble = el("div", { class: `runner-bubble bubble-${kind}`, text: kind === "boost" ? "⚡" : "💢" });
    runner.append(bubble);
    window.setTimeout(() => bubble.remove(), 900);
  }

  function updatePositions(progresses: number[]): void {
    for (let i = 0; i < progresses.length; i++) {
      const pct = Math.max(0, Math.min(100, progresses[i] * 100));
      runners[i].style.left = `${pct}%`;
    }
  }

  function updateRanks(progresses: number[]): void {
    const order = progresses.map((_, i) => i).sort((a, b) => progresses[b] - progresses[a]);
    for (let pos = 0; pos < order.length; pos++) {
      const i = order[pos];
      rankBadges[i].textContent = `${pos + 1}`;
      rankBadges[i].classList.toggle("rank-lead", pos === 0);
    }
  }

  function maybeEndspurt(progresses: number[]): void {
    if (endspurtShown) return;
    let leader = 0;
    for (const p of progresses) leader = Math.max(leader, p);
    if (leader < 0.75) return;
    endspurtShown = true;
    board.classList.add("sprinting");
    endspurt.classList.add("show");
    cheerCrowd();
    window.setTimeout(() => endspurt.classList.remove("show"), 1300);
  }

  function finish(order: number[]): void {
    if (timer != null) clearInterval(timer);
    const bets = race!.bets;
    const s = settle(order, race!.odds, bets);
    const rewardBonus = run!.raceTempRewardBonus;
    run!.budget += s.net + rewardBonus;
    run!.lastResult = {
      order,
      winPayout: s.winPayout,
      placePayout: s.placePayout,
      stakeTotal: s.stakeTotal,
      rewardBonus,
      eventCount: eventKinds.length,
      hadWin: bets.winStake > 0,
      hadPlace: bets.placeIdx != null && bets.placeStake > 0,
      winHit: s.winHit,
      placeHit: s.placeHit
    };
    lanes[order[0]]?.classList.add("winner");
    board.classList.add("race-finished");
    finishBurst.classList.add("show");
    for (const runner of runners) runner.classList.remove("runner-running");
    cheerCrowd();

    // Mid-Race-Folgeeffekte fuers naechste Rennen + Post-Race-Event aufloesen.
    const last = isLastRace(run!);
    applyRaceAftereffects(run!, eventKinds);
    run!.lastRaceAsselIndex = run!.playerAsselIndex;
    const playerRank = order.indexOf(run!.playerAsselIndex) + 1;
    resolvePostRaceEvent(run!, playerRank, last);

    // Notgroschen: bei Budget 0 einmalig retten (nur wenn es weitergeht).
    if (run!.budget <= 0 && !last) grantBrokeStipendIfNeeded(run!);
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
    updateRanks(frame.progresses);
    maybeEndspurt(frame.progresses);
    if (frame.event) {
      eventKinds.push(frame.event.kind);
      showCallout(t(frame.event.labelKey));
      flashLanes(frame.event.boosted, frame.event.slowed);
    }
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
    if (frame.event) eventKinds.push(frame.event.kind);
    let guard = 0;
    while (!frame.finished && guard < 100000) {
      frame = sim.step();
      if (frame.event) eventKinds.push(frame.event.kind);
      guard++;
    }
    updatePositions(frame.progresses);
    updateRanks(frame.progresses);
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
