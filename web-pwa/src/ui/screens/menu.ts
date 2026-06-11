import { el } from "../dom";
import { shell, button } from "../layout";
import { t, toggleLocale } from "../../i18n";
import { loadRun } from "../../state/persistence";
import type { AppCtx } from "../router";
import { stableScreen } from "./stable";
import { preRaceScreen } from "./preRace";

export function menuScreen(app: AppCtx): HTMLElement {
  const saved = loadRun();

  const hero = el("div", { class: "menu-hero" }, [
    el("div", { class: "menu-logo" }, [el("span", { text: "🐛" })]),
    el("h1", { class: "menu-title", text: t("APP_TITLE") }),
    el("p", { class: "menu-tagline", text: t("APP_TAGLINE") })
  ]);

  const actions: Node[] = [
    button(t("MENU_NEW_RUN"), () => app.go(stableScreen), { primary: true })
  ];
  if (saved) {
    actions.push(
      button(t("MENU_CONTINUE"), () => {
        app.run = saved;
        app.go(preRaceScreen);
      })
    );
  }

  const langToggle = button(
    t("MENU_LANGUAGE"),
    () => {
      toggleLocale();
      app.go(menuScreen);
    },
    { class: "btn-ghost" }
  );

  return shell({
    right: langToggle,
    body: [hero, el("div", { class: "menu-actions" }, actions)]
  });
}
