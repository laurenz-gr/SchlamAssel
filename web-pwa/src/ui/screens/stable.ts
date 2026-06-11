import { el } from "../dom";
import { shell, button } from "../layout";
import { asselAvatar } from "../components";
import { t } from "../../i18n";
import { ASSELS, asselTraits } from "../../data";
import { createRun } from "../../state/runState";
import { saveRun } from "../../state/persistence";
import type { AppCtx } from "../router";
import { menuScreen } from "./menu";
import { raceOfferScreen } from "./raceOffer";

function statBar(label: string, value: number): HTMLElement {
  const pct = Math.max(4, Math.min(100, (value / 7) * 100));
  return el("div", { class: "stat" }, [
    el("span", { class: "stat-label", text: label }),
    el("span", { class: "stat-track" }, [el("span", { class: "stat-fill", style: { width: `${pct}%` } })])
  ]);
}

export function stableScreen(app: AppCtx): HTMLElement {
  let selected = 0;

  const grid = el("div", { class: "card-grid" });

  function render(): void {
    grid.replaceChildren();
    ASSELS.forEach((a, i) => {
      const traitNames = asselTraits(a)
        .map((tr) => t(tr.nameKey))
        .join(" · ");
      const card = el(
        "button",
        {
          class: "assel-card" + (i === selected ? " selected" : ""),
          type: "button",
          onclick: () => {
            selected = i;
            render();
          }
        },
        [
          el("div", { class: "assel-card-head" }, [
            asselAvatar(a, 52),
            el("div", {}, [
              el("div", { class: "assel-name", text: t(a.nameKey) }),
              el("div", { class: "assel-style", text: t(a.styleKey) })
            ])
          ]),
          el("div", { class: "stat-grid" }, [
            statBar("Tempo", a.baseSpeed),
            statBar("Start", a.acceleration),
            statBar("Ausd.", a.stamina),
            statBar("Kurve", a.cornering)
          ]),
          traitNames ? el("div", { class: "assel-traits", text: traitNames }) : null
        ]
      );
      grid.append(card);
    });
  }
  render();

  return shell({
    title: t("STABLE_TITLE"),
    right: button(t("COMMON_BACK"), () => app.go(menuScreen), { class: "btn-ghost" }),
    body: [el("p", { class: "hint", text: t("STABLE_HINT") }), grid],
    actions: [
      button(t("COMMON_START_RUN"), () => {
        const run = createRun(selected);
        app.run = run;
        app.race = null;
        saveRun(run);
        app.go(raceOfferScreen);
      }, { primary: true })
    ]
  });
}
