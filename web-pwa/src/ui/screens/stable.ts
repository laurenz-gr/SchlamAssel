import { el } from "../dom";
import { shell, button } from "../layout";
import { asselAvatar } from "../components";
import { t } from "../../i18n";
import { ASSELS } from "../../data";
import {
  START_TEAM_SIZE,
  createRun,
  field,
  trainingFor
} from "../../state/runState";
import {
  applyStableChoice,
  trainingDisplayChips,
  type StableChoiceId
} from "../../state/stableTraining";
import { saveRun } from "../../state/persistence";
import type { AppCtx } from "../router";
import { menuScreen } from "./menu";
import { raceOfferScreen } from "./raceOffer";
import { shopScreen } from "./shop";

const TRAIN_CHOICES: { id: StableChoiceId; labelKey: string }[] = [
  { id: "sprint", labelKey: "STABLE_TRAIN_SPRINT" },
  { id: "corners", labelKey: "STABLE_TRAIN_CORNERS" },
  { id: "stamina", labelKey: "STABLE_TRAIN_STAMINA" }
];

/** Run-Start: kompaktes Team aus START_TEAM_SIZE Asseln wählen. */
export function startStableScreen(app: AppCtx): HTMLElement {
  const selected = new Set<number>([0, 1, 2]);
  let active = 0;
  const grid = el("div", { class: "roster-pick-grid" });
  const counter = el("span", { class: "roster-pick-count" });

  function updateCounter(): void {
    counter.textContent = `${t("STABLE_TEAM_LABEL")} ${selected.size}/${START_TEAM_SIZE}`;
  }

  function render(): void {
    grid.replaceChildren();
    ASSELS.forEach((a, i) => {
      const isOn = selected.has(i);
      const card = el(
        "button",
        {
          class: "roster-pick-card" + (isOn ? " on" : "") + (i === active && isOn ? " active" : ""),
          type: "button",
          onclick: () => {
            if (isOn && selected.size > 1) {
              selected.delete(i);
              if (active === i) active = [...selected].sort((x, y) => x - y)[0] ?? 0;
            } else if (!isOn && selected.size < START_TEAM_SIZE) {
              selected.add(i);
              active = i;
            } else if (isOn) {
              active = i;
            }
            render();
          }
        },
        [asselAvatar(a, 40), el("span", { class: "roster-pick-name", text: t(a.nameKey) })]
      );
      grid.append(card);
    });
    updateCounter();
  }
  render();

  return shell({
    title: t("STABLE_TITLE_TEAM"),
    right: button(t("COMMON_BACK"), () => app.go(menuScreen), { class: "btn-ghost" }),
    body: [counter, grid],
    actions: [
      button(
        t("COMMON_START_RUN"),
        () => {
          const owned = [...selected].sort((a, b) => a - b);
          const run = createRun(owned, active);
          app.run = run;
          app.race = null;
          saveRun(run);
          app.go(raceOfferScreen);
        },
        { primary: true, disabled: selected.size !== START_TEAM_SIZE }
      )
    ]
  });
}

/** Zwischen Rennen: eine Assel trainieren, dann Shop. */
export function trainStableScreen(app: AppCtx): HTMLElement {
  const run = app.run;
  if (!run) return menuScreen(app);

  const assels = field();
  const trainIdx = run.lastRaceAsselIndex;
  const assel = assels[trainIdx];
  if (!assel) return menuScreen(app);

  const training = trainingFor(run, trainIdx);
  const chips = trainingDisplayChips(training);

  const head = el("div", { class: "stable-train-head" }, [
    asselAvatar(assel, 48),
    el("div", { class: "stable-train-meta" }, [
      el("div", { class: "stable-train-name", text: t(assel.nameKey) }),
      chips.length
        ? el(
            "div",
            { class: "fx-chips stable-train-chips" },
            chips.map((c) =>
              el("span", { class: "fx-chip fx-good" }, [
                el("span", { text: t(c.labelKey) }),
                el("strong", { text: c.value })
              ])
            )
          )
        : null
    ])
  ]);

  const choices = el(
    "div",
    { class: "stable-train-row" },
    TRAIN_CHOICES.map((c) =>
      button(t(c.labelKey), () => {
        applyStableChoice(trainingFor(run, trainIdx), c.id);
        saveRun(run);
        app.go(shopScreen);
      }, { class: "stable-train-btn" })
    )
  );

  return shell({
    title: t("STABLE_TRAIN_TITLE"),
    right: el("span", { class: "budget-pill", text: `${t("LABEL_BUDGET")}: ${run.budget}` }),
    body: [head, choices]
  });
}

/** Alias für Menü: Run-Start-Stall. */
export function stableScreen(app: AppCtx): HTMLElement {
  return startStableScreen(app);
}
