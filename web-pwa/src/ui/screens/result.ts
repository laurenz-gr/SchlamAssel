import { el } from "../dom";
import { shell, button } from "../layout";
import { asselAvatar, coin } from "../components";
import { t } from "../../i18n";
import { field, isLastRace } from "../../state/runState";
import { saveRun } from "../../state/persistence";
import type { AppCtx } from "../router";
import { menuScreen } from "./menu";
import { shopScreen } from "./shop";
import { endScreen } from "./end";

export function resultScreen(app: AppCtx): HTMLElement {
  const run = app.run;
  if (!run || !run.lastResult) return menuScreen(app);

  const assels = field();
  const lr = run.lastResult;
  const net = lr.winPayout + lr.placePayout - lr.stakeTotal;
  const isBankrupt = run.outcome === "bankrupt";
  const last = isLastRace(run);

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

  const netClass = net > 0 ? "net-pos" : net < 0 ? "net-neg" : "";
  const ledger = el("div", { class: "ledger" }, [
    el("div", { class: "ledger-line" }, [
      el("span", { text: t("RESULT_PAYOUT") }),
      el("span", { text: coin(lr.winPayout + lr.placePayout) })
    ]),
    el("div", { class: "ledger-line" }, [
      el("span", { text: t("RESULT_STAKE") }),
      el("span", { text: `-${coin(lr.stakeTotal)}` })
    ]),
    el("div", { class: `ledger-line ledger-net ${netClass}` }, [
      el("span", { text: t("RESULT_NET") }),
      el("span", { text: `${net >= 0 ? "+" : ""}${coin(net)}` })
    ])
  ]);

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
    primary = button(t("RESULT_TO_SHOP"), () => app.go(shopScreen), { primary: true });
  }

  return shell({
    title: t("RESULT_TITLE"),
    right: el("span", { class: "budget-pill", text: `${t("LABEL_BUDGET")}: ${coin(run.budget)}` }),
    body: betStatus ? [podium, betStatus, ledger] : [podium, ledger],
    actions: [primary]
  });
}
