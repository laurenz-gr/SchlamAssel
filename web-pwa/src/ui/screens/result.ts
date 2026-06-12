import { el } from "../dom";
import { shell, button } from "../layout";
import { asselAvatar, coin } from "../components";
import { t } from "../../i18n";
import { field, isLastRace } from "../../state/runState";
import type { EventCardPayload, EventChip } from "../../state/runState";
import { saveRun } from "../../state/persistence";
import { raceReviewItems, raceReviewMoodKey } from "../../state/raceReview";
import type { AppCtx } from "../router";
import { menuScreen } from "./menu";
import { trainStableScreen } from "./stable";
import { endScreen } from "./end";

const POST_EVENT_ICON: Record<string, string> = {
  post_sponsor_tip: "💸",
  post_repair_costs: "🔧",
  event_rival_sabotage: "🐀",
  event_illegal_mod_deal: "🧷"
};

function animateCount(node: HTMLElement, to: number, render: (v: number) => string, ms = 650): void {
  const reduce = window.matchMedia("(prefers-reduced-motion: reduce)").matches;
  if (reduce || to === 0) {
    node.textContent = render(to);
    return;
  }
  const start = performance.now();
  function frame(now: number): void {
    const k = Math.min(1, (now - start) / ms);
    const eased = 1 - Math.pow(1 - k, 3);
    node.textContent = render(Math.round(to * eased));
    if (k < 1) requestAnimationFrame(frame);
  }
  requestAnimationFrame(frame);
}

function postEventCard(payload: EventCardPayload): HTMLElement {
  const icon = POST_EVENT_ICON[payload.id] ?? "✨";
  const chips = payload.chips.length
    ? el(
        "div",
        { class: "fx-chips" },
        payload.chips.map((chip: EventChip) =>
          el("span", { class: `fx-chip fx-${chip.tone}` }, [
            el("span", { text: t(chip.labelKey) }),
            chip.value ? el("strong", { text: chip.value }) : null
          ])
        )
      )
    : null;
  return el("article", { class: "event-card event-card-post" }, [
    el("div", { class: "event-card-body" }, [
      el("div", { class: "event-kicker", text: t("EVENT_POST_KICKER") }),
      el("div", { class: "event-headline" }, [
        el("span", { class: "event-icon", text: icon }),
        el("h2", { class: "event-title", text: t(payload.titleKey) })
      ]),
      el("p", { class: "event-desc", text: t(payload.descKey) }),
      chips
    ])
  ]);
}

function raceReviewCard(playerRank: number, net: number, eventCount: number, wonBet: boolean): HTMLElement {
  const items = raceReviewItems({ playerRank, net, eventCount, wonBet });
  return el("article", { class: "race-review-card" }, [
    el("div", { class: "race-review-kicker", text: t("RESULT_REVIEW_KICKER") }),
    el("div", { class: "race-review-mood", text: t(raceReviewMoodKey(playerRank, net)) }),
    el(
      "div",
      { class: "race-review-items" },
      items.map((item) =>
        el("div", { class: `race-review-item review-${item.tone}` }, [
          el("span", { text: t(item.labelKey) }),
          el("strong", { text: item.value })
        ])
      )
    )
  ]);
}

export function resultScreen(app: AppCtx): HTMLElement {
  const run = app.run;
  if (!run || !run.lastResult) return menuScreen(app);

  const assels = field();
  const lr = run.lastResult;
  const rewardBonus = lr.rewardBonus ?? 0;
  const payoutTotal = lr.winPayout + lr.placePayout;
  const net = payoutTotal + rewardBonus - lr.stakeTotal;
  const isBankrupt = run.outcome === "bankrupt";
  const last = isLastRace(run);
  const playerWon = !isBankrupt && lr.order[0] === run.playerAsselIndex;
  const playerRank = lr.order.indexOf(run.playerAsselIndex) + 1;
  const wonBet = lr.winHit || lr.placeHit;

  const celebration = playerWon
    ? el("div", { class: "win-celebration" }, [
        el("span", { class: "win-trophy", text: "🏆" }),
        el("span", { class: "win-fanfare", text: t("RESULT_WIN_FANFARE") })
      ])
    : null;

  const podium = el(
    "ol",
    { class: "podium" },
    lr.order.map((idx, pos) =>
      el("li", { class: "podium-row" + (idx === run.playerAsselIndex ? " you" : "") + (pos < 3 ? " paid" : "") }, [
        el("span", { class: "podium-pos", text: `${pos + 1}` }),
        asselAvatar(assels[idx], 32),
        el("span", { class: "podium-name", text: t(assels[idx].nameKey) })
      ])
    )
  );

  const betRows: HTMLElement[] = [];
  if (lr.hadWin) {
    betRows.push(
      el("div", { class: `bet-status ${lr.winHit ? "hit" : "miss"}` }, [
        el("span", { text: t("PRE_RACE_BET_WIN") }),
        el("span", {
          text: lr.winHit ? `${t("BET_HIT")} +${coin(lr.winPayout)}` : t("BET_MISS")
        })
      ])
    );
  }
  if (lr.hadPlace) {
    betRows.push(
      el("div", { class: `bet-status ${lr.placeHit ? "hit" : "miss"}` }, [
        el("span", { text: t("PRE_RACE_BET_PLACE") }),
        el("span", {
          text: lr.placeHit ? `${t("BET_HIT")} +${coin(lr.placePayout)}` : t("BET_MISS")
        })
      ])
    );
  }
  const betStatus = betRows.length ? el("div", { class: "bet-status-list" }, betRows) : null;
  const postCard = run.lastPostEvent && run.postEventResolvedFor === run.raceIndex ? postEventCard(run.lastPostEvent) : null;
  const reviewCard = raceReviewCard(playerRank, net, lr.eventCount ?? 0, wonBet);

  const netClass = net > 0 ? "net-pos" : net < 0 ? "net-neg" : "";
  const payoutVal = el("span", { text: coin(payoutTotal) });
  const netVal = el("span", { text: `${net >= 0 ? "+" : ""}${coin(net)}` });
  const ledger = el("div", { class: "ledger" }, [
    el("div", { class: "ledger-line" }, [el("span", { text: t("RESULT_PAYOUT") }), payoutVal]),
    rewardBonus > 0
      ? el("div", { class: "ledger-line" }, [
          el("span", { text: t("RESULT_EVENT_BONUS") }),
          el("span", { text: `+${coin(rewardBonus)}` })
        ])
      : null,
    el("div", { class: "ledger-line" }, [
      el("span", { text: t("RESULT_STAKE") }),
      el("span", { text: `-${coin(lr.stakeTotal)}` })
    ]),
    el("div", { class: `ledger-line ledger-net ${netClass}` }, [el("span", { text: t("RESULT_NET") }), netVal])
  ]);

  window.setTimeout(() => {
    animateCount(payoutVal, payoutTotal, (v) => coin(v));
    animateCount(netVal, net, (v) => `${v >= 0 ? "+" : ""}${coin(v)}`);
  }, 0);

  let primary: HTMLElement;
  if (isBankrupt) {
    primary = button(t("RESULT_CONTINUE"), () => app.go(endScreen), { primary: true });
  } else if (last) {
    primary = button(t("RESULT_CONTINUE"), () => {
      run.finished = true;
      run.outcome = "win";
      saveRun(run);
      app.go(endScreen);
    }, { primary: true });
  } else {
    primary = button(t("RESULT_TO_STABLE"), () => app.go(trainStableScreen), { primary: true });
  }

  return shell({
    title: t("RESULT_TITLE"),
    right: el("span", { class: "budget-pill", text: `${t("LABEL_BUDGET")}: ${coin(run.budget)}` }),
    body: [celebration, podium, reviewCard, betStatus, postCard, ledger].filter((n): n is HTMLElement => n != null),
    actions: [primary]
  });
}
