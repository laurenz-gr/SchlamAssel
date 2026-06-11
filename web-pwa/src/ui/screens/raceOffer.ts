import { trackById } from "../../data";
import { t } from "../../i18n";
import { raceOffersForRun, selectRaceOffer } from "../../state/runState";
import { saveRun } from "../../state/persistence";
import { trackTile } from "../assets";
import { coin } from "../components";
import { el } from "../dom";
import { button, shell } from "../layout";
import type { RaceOffer, RaceOfferRisk } from "../../engine/offers";
import type { AppCtx } from "../router";
import { menuScreen } from "./menu";
import { preRaceScreen } from "./preRace";

const RISK_TITLE: Record<RaceOfferRisk, string> = {
  safe: "OFFER_SAFE",
  balanced: "OFFER_BALANCED",
  risky: "OFFER_RISKY",
  boss: "OFFER_BOSS"
};

const RISK_DESC: Record<RaceOfferRisk, string> = {
  safe: "OFFER_SAFE_DESC",
  balanced: "OFFER_BALANCED_DESC",
  risky: "OFFER_RISKY_DESC",
  boss: "OFFER_BOSS_DESC"
};

function offerCard(app: AppCtx, offer: RaceOffer): HTMLElement | null {
  const run = app.run;
  const track = trackById(offer.trackId);
  if (!run || !track) return null;

  return el("article", { class: `offer-card offer-${offer.risk}` }, [
    el("div", {
      class: "offer-thumb",
      style: { backgroundImage: `url(${trackTile(track.surface)})` }
    }, [offer.isBoss ? el("span", { class: "boss-flag", text: t("BOSS_TAG") }) : null]),
    el("div", { class: "offer-body" }, [
      el("div", { class: "offer-kicker", text: t(RISK_TITLE[offer.risk]) }),
      el("h2", { class: "offer-name", text: t(track.nameKey) }),
      el("p", { class: "offer-desc", text: t(RISK_DESC[offer.risk]) }),
      el("div", { class: "track-tags" }, [
        el("span", { class: "chip", text: t(`SURFACE_${track.surface.toUpperCase()}`) }),
        el("span", { class: "chip", text: `💧 ${Math.round(track.humidity * 100)}%` }),
        el("span", { class: "chip", text: `🔆 ${Math.round(track.temperature * 100)}%` }),
        offer.budgetBonus > 0 ? el("span", { class: "chip chip-gold", text: `${t("OFFER_BONUS")} +${coin(offer.budgetBonus)}` }) : null
      ]),
      button(t("OFFER_CHOOSE"), () => {
        selectRaceOffer(run, offer);
        app.race = null;
        saveRun(run);
        app.go(preRaceScreen);
      }, { primary: offer.risk === "risky" || offer.risk === "boss", class: "offer-button" })
    ])
  ]);
}

export function raceOfferScreen(app: AppCtx): HTMLElement {
  const run = app.run;
  if (!run) return menuScreen(app);

  const offerCards = raceOffersForRun(run)
    .map((offer) => offerCard(app, offer))
    .filter((card): card is HTMLElement => card != null);

  return shell({
    title: t("OFFER_TITLE"),
    right: el("span", { class: "budget-pill", text: `${t("LABEL_BUDGET")}: ${coin(run.budget)}` }),
    body: [
      el("p", { class: "hint", text: t("OFFER_HINT") }),
      el("div", { class: "offer-list" }, offerCards)
    ]
  });
}
