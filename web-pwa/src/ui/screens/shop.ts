import { el } from "../dom";
import { shell, button } from "../layout";
import { coin } from "../components";
import { t } from "../../i18n";
import { upgradeById } from "../../data";
import { saveRun } from "../../state/persistence";
import { advanceClimate } from "../../state/runState";
import { shopOffersForRun, isOwned, buyUpgrade } from "../../state/shop";
import { upgradeChips } from "../../engine/upgradeEffects";
import type { Upgrade } from "../../domain/types";
import type { AppCtx } from "../router";
import { menuScreen } from "./menu";
import { raceOfferScreen } from "./raceOffer";

export function shopScreen(app: AppCtx): HTMLElement {
  const run = app.run;
  if (!run) return menuScreen(app);

  const offers = shopOffersForRun(run);
  const list = el("div", { class: "shop-list" });
  const ownedBox = el("div", { class: "shop-owned" });
  const budgetPill = el("span", { class: "budget-pill", text: `${t("LABEL_BUDGET")}: ${coin(run.budget)}` });

  function upgradeCard(up: Upgrade): HTMLElement {
    const owned = isOwned(run!, up);
    const affordable = run!.budget >= up.cost;
    let label = `${t("SHOP_BUY")} · ${coin(up.cost)}`;
    let disabled = false;
    if (owned) {
      label = t("SHOP_OWNED");
      disabled = true;
    } else if (!affordable) {
      label = t("SHOP_TOO_EXPENSIVE");
      disabled = true;
    }

    const buy = button(
      label,
      () => {
        if (!buyUpgrade(run!, up)) return;
        saveRun(run!);
        rerender();
      },
      { disabled, primary: up.isRelic, class: "shop-buy" }
    );

    const chips = el(
      "div",
      { class: "fx-chips shop-fx" },
      upgradeChips(up).map((c) =>
        el("span", { class: `fx-chip fx-${c.tone}` }, [
          el("span", { text: t(c.labelKey) }),
          ...(c.value ? [el("strong", { text: c.value })] : [])
        ])
      )
    );

    return el("article", { class: `shop-card${up.isRelic ? " relic" : ""}${owned ? " owned" : ""}` }, [
      el("div", { class: "shop-swatch", style: { background: up.color } }),
      el("div", { class: "shop-info" }, [
        el("div", { class: "shop-kicker", text: up.isRelic ? t("SHOP_RELIC_TAG") : t("SHOP_UPGRADE_TAG") }),
        el("div", { class: "shop-name", text: t(up.nameKey) }),
        chips,
        buy
      ])
    ]);
  }

  function renderOwned(): void {
    ownedBox.replaceChildren();
    ownedBox.append(el("div", { class: "shop-owned-title", text: t("SHOP_OWNED_TITLE") }));
    if (run!.boughtUpgradeIds.length === 0) {
      ownedBox.append(el("p", { class: "hint", text: t("SHOP_NONE_OWNED") }));
      return;
    }
    const chips = el("div", { class: "owned-chips" });
    for (const id of run!.boughtUpgradeIds) {
      const up = upgradeById(id);
      if (!up) continue;
      const fx = upgradeChips(up)[0];
      chips.append(
        el("span", { class: "owned-chip" }, [
          el("span", { class: "owned-dot", style: { background: up.color } }),
          el("span", { text: t(up.nameKey) }),
          ...(fx ? [el("strong", { class: "owned-fx", text: fx.value ?? t(fx.labelKey) })] : [])
        ])
      );
    }
    ownedBox.append(chips);
  }

  function rerender(): void {
    list.replaceChildren(...offers.map(upgradeCard));
    renderOwned();
    budgetPill.textContent = `${t("LABEL_BUDGET")}: ${coin(run!.budget)}`;
  }

  rerender();

  return shell({
    title: t("SHOP_TITLE"),
    right: budgetPill,
    body: [list, ownedBox],
    actions: [
      button(
        t("SHOP_NEXT_RACE"),
        () => {
          run.raceIndex += 1;
          run.lastResult = null;
          app.race = null;
          advanceClimate(run);
          saveRun(run);
          app.go(raceOfferScreen);
        },
        { primary: true }
      )
    ]
  });
}
