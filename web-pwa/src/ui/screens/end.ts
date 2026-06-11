import { el } from "../dom";
import { shell, button } from "../layout";
import { coin } from "../components";
import { t } from "../../i18n";
import { clearRun } from "../../state/persistence";
import type { AppCtx } from "../router";
import { menuScreen } from "./menu";

export function endScreen(app: AppCtx): HTMLElement {
  const run = app.run;
  const won = run?.outcome === "win";
  const budget = run?.budget ?? 0;

  clearRun();

  return shell({
    body: el("div", { class: "end-card" }, [
      el("div", { class: "end-emoji", text: won ? "🏆" : "💸" }),
      el("h1", { class: "end-title", text: won ? t("END_WIN_TITLE") : t("END_BANKRUPT_TITLE") }),
      el("p", { class: "end-text", text: won ? t("END_WIN_TEXT") : t("END_BANKRUPT_TEXT") }),
      el("div", { class: "end-budget", text: `${t("END_FINAL_BUDGET")}: ${coin(Math.max(0, budget))}` })
    ]),
    actions: [
      button(t("END_BACK_MENU"), () => {
        app.run = null;
        app.race = null;
        app.go(menuScreen);
      }, { primary: true })
    ]
  });
}
