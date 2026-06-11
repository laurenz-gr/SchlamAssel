import { el } from "../dom";
import { shell, button } from "../layout";
import { coin } from "../components";
import { t } from "../../i18n";
import { saveRun } from "../../state/persistence";
import { UPGRADES } from "../../state/shop";
import type { AppCtx } from "../router";
import { menuScreen } from "./menu";
import { raceOfferScreen } from "./raceOffer";

export function shopScreen(app: AppCtx): HTMLElement {
  const run = app.run;
  if (!run) return menuScreen(app);

  const list = el("div", { class: "shop-list" });

  function render(): void {
    list.replaceChildren();
    for (const up of UPGRADES) {
      const owned = run!.boughtUpgradeIds.includes(up.id);
      const affordable = run!.budget >= up.price;
      let label = `${t("SHOP_BUY")} · ${coin(up.price)}`;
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
          if (run!.boughtUpgradeIds.includes(up.id) || run!.budget < up.price) return;
          run!.budget -= up.price;
          up.apply(run!);
          run!.boughtUpgradeIds.push(up.id);
          saveRun(run!);
          render();
          budgetPill.textContent = `${t("LABEL_BUDGET")}: ${coin(run!.budget)}`;
        },
        { disabled, class: "shop-buy" }
      );
      list.append(
        el("div", { class: "shop-card" + (owned ? " owned" : "") }, [
          el("div", { class: "shop-info" }, [
            el("div", { class: "shop-name", text: t(up.titleKey) }),
            el("div", { class: "shop-desc", text: t(up.descKey) })
          ]),
          buy
        ])
      );
    }
  }

  const budgetPill = el("span", { class: "budget-pill", text: `${t("LABEL_BUDGET")}: ${coin(run.budget)}` });
  render();

  return shell({
    title: t("SHOP_TITLE"),
    right: budgetPill,
    body: list,
    actions: [
      button(t("SHOP_NEXT_RACE"), () => {
        run.raceIndex += 1;
        run.lastResult = null;
        app.race = null;
        saveRun(run);
        app.go(raceOfferScreen);
      }, { primary: true })
    ]
  });
}
