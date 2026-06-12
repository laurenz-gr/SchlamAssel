import { trackById } from "../../data";
import { t } from "../../i18n";
import { raceOffersForRun, selectRaceOffer, pressureLevel, field } from "../../state/runState";
import { asselAvatar } from "../components";
import type { RunState } from "../../state/runState";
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

function climateLabel(run: RunState): string {
  const key = run.climateType === "wet" ? "CLIMATE_WET" : run.climateType === "dry" ? "CLIMATE_DRY" : "CLIMATE_MIXED";
  return `${t(key)} (${run.climateRemaining})`;
}

/** Kleiner Druck-Hinweis-Chip auf der Angebotskarte (selbsterklaerend). */
function pressureChip(risk: RaceOfferRisk): HTMLElement | null {
  if (risk === "safe") return el("span", { class: "chip chip-calm", text: `🧘 ${t("OFFER_PRESSURE_DOWN")}` });
  if (risk === "risky" || risk === "boss") return el("span", { class: "chip chip-heat", text: `🔥 ${t("OFFER_PRESSURE_UP")}` });
  return null;
}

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
        offer.budgetBonus > 0 ? el("span", { class: "chip chip-gold", text: `${t("OFFER_BONUS")} +${coin(offer.budgetBonus)}` }) : null,
        pressureChip(offer.risk)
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

  const level = pressureLevel(run);
  const deployAssel = field()[run.playerAsselIndex];
  const status = el("div", { class: "event-status" }, [
    el("span", { class: "status-pill", text: `${t("STATUS_CLIMATE")}: ${climateLabel(run)}` }),
    el("span", { class: `status-pill ${level >= 2 ? "status-warn" : ""}`, text: `${t("STATUS_PRESSURE")}: ${t(`PRESSURE_LEVEL_${level}`)}` }),
    deployAssel
      ? el("span", { class: "status-pill status-deploy" }, [
          el("span", { text: `${t("LABEL_DEPLOYMENT")}: ` }),
          asselAvatar(deployAssel, 22),
          el("span", { text: t(deployAssel.nameKey) })
        ])
      : null
  ]);

  const body: HTMLElement[] = [status, el("div", { class: "offer-list" }, offerCards)];

  return shell({
    title: t("OFFER_TITLE"),
    right: el("span", { class: "budget-pill", text: `${t("LABEL_BUDGET")}: ${coin(run.budget)}` }),
    body
  });
}
