import { el } from "../dom";
import { shell, button, stepper } from "../layout";
import { asselAvatar, coin, rosterStrip } from "../components";
import { t } from "../../i18n";
import { field, currentTrack, buildMods, setActiveAssel } from "../../state/runState";
import type { EventChip } from "../../state/runState";
import { resolvePreRaceEvent } from "../../state/eventFlow";
import { syncBetPicksAfterRosterChange } from "../../state/betSync";
import { saveRun } from "../../state/persistence";
import { computeBettingOdds, winChanceBucketKey, type BettingOdds } from "../../engine/odds";
import { Rng, raceSeed } from "../../engine/rng";
import { trackTile } from "../assets";
import type { AppCtx, BetSelection } from "../router";
import { menuScreen } from "./menu";
import { raceScreen } from "./race";

const fmtOdds = (x: number) => x.toFixed(1);

const PRE_EVENT_ICON: Record<string, string> = {
  pre_stable_tonic: "🧪",
  pre_crowded_track: "👥",
  event_bookmaker_inspection: "🕵️",
  event_power_outage: "🔌",
  event_humidity_burst: "💧",
  event_sponsor_dare: "🎯"
};

export function preRaceScreen(app: AppCtx): HTMLElement {
  const run = app.run;
  if (!run) return menuScreen(app);

  const preEvent = resolvePreRaceEvent(run);
  saveRun(run);

  const assels = field();
  const track = currentTrack(run);

  const bets: BetSelection = {
    winIdx: 0,
    winStake: Math.min(2, run.budget),
    placeIdx: null,
    placeStake: 0
  };

  let odds: BettingOdds = computeBettingOdds(
    assels,
    track,
    buildMods(run),
    new Rng((raceSeed(run.seed, run.raceIndex) ^ 0x5bd1e995) >>> 0)
  );
  bets.winIdx = odds.favoriteIdx;

  const eventChip = (chip: EventChip): HTMLElement =>
    el("span", { class: `fx-chip fx-${chip.tone}` }, [
      el("span", { text: t(chip.labelKey) }),
      chip.value ? el("strong", { text: chip.value }) : null
    ]);

  const eventBanner = el("div", { class: "event-banner" }, [
    el("span", { class: "event-banner-icon", text: PRE_EVENT_ICON[preEvent.id] ?? "✨" }),
    el("div", { class: "event-banner-text" }, [
      el("div", { class: "event-banner-title", text: t(preEvent.titleKey) }),
      el("div", { class: "event-banner-desc", text: t(preEvent.descKey) }),
      preEvent.chips.length ? el("div", { class: "fx-chips" }, preEvent.chips.map(eventChip)) : null
    ])
  ]);

  const rosterHost = el("div");
  const content = el("div", { class: "prerace" });

  function recomputeOdds(): void {
    odds = computeBettingOdds(
      assels,
      track,
      buildMods(run!),
      new Rng((raceSeed(run!.seed, run!.raceIndex) ^ 0x5bd1e995) >>> 0)
    );
  }

  function clampStakes(): void {
    bets.winStake = Math.max(0, Math.min(bets.winStake, run!.budget - bets.placeStake));
    if (bets.placeIdx == null) bets.placeStake = 0;
    bets.placeStake = Math.max(0, Math.min(bets.placeStake, run!.budget - bets.winStake));
  }

  function onRosterSelect(newIdx: number): void {
    if (newIdx === run!.playerAsselIndex) return;
    const oldIdx = run!.playerAsselIndex;
    setActiveAssel(run!, newIdx);
    syncBetPicksAfterRosterChange(bets, oldIdx, newIdx);
    recomputeOdds();
    saveRun(run!);
    render();
  }

  function renderRoster(): void {
    rosterHost.replaceChildren(
      rosterStrip(assels, run!.ownedAsselIndexes, run!.playerAsselIndex, onRosterSelect)
    );
  }

  function render(): void {
    clampStakes();
    renderRoster();

    const rows = assels.map((a, i) => {
      const isWin = bets.winIdx === i;
      const isPlace = bets.placeIdx === i;
      const isYou = run!.playerAsselIndex === i;
      const isFav = odds.favoriteIdx === i;
      const tags: Node[] = [];
      if (isYou) tags.push(el("span", { class: "tag tag-you", text: t("LABEL_YOUR_ASSEL") }));
      if (isFav) tags.push(el("span", { class: "tag tag-fav", text: t("LABEL_FAVORITE") }));

      return el("div", { class: "odds-row" + (isWin ? " win" : "") }, [
        el(
          "button",
          {
            class: "odds-pick",
            type: "button",
            onclick: () => {
              bets.winIdx = i;
              render();
            }
          },
          [
            asselAvatar(a, 40),
            el("div", { class: "odds-info" }, [
              el("div", { class: "odds-name" }, [el("span", { text: t(a.nameKey) }), ...tags]),
              el("div", {
                class: "odds-chance",
                text: t(winChanceBucketKey(odds.winProbs[i]))
              })
            ])
          ]
        ),
        el("div", { class: "odds-values" }, [
          el("div", { class: "odds-num" }, [
            el("span", { class: "odds-cap", text: t("PRE_RACE_BET_WIN") }),
            el("span", { class: "odds-dec", text: fmtOdds(odds.winOdds[i]) })
          ]),
          el(
            "button",
            {
              class: "odds-place" + (isPlace ? " active" : ""),
              type: "button",
              onclick: () => {
                bets.placeIdx = isPlace ? null : i;
                if (bets.placeIdx != null && bets.placeStake === 0) bets.placeStake = 1;
                render();
              }
            },
            [
              el("span", { class: "odds-cap", text: t("PRE_RACE_BET_PLACE") }),
              el("span", { class: "odds-dec", text: fmtOdds(odds.placeOdds[i]) })
            ]
          )
        ])
      ]);
    });

    const stakes = el("div", { class: "stakes" }, [
      el("div", { class: "stake-line" }, [
        el("span", { class: "stake-label", text: t("PRE_RACE_BET_WIN") }),
        stepper(bets.winStake, (n) => { bets.winStake = n; render(); }, 0, run!.budget)
      ]),
      el("div", { class: "stake-line" + (bets.placeIdx == null ? " disabled" : "") }, [
        el("span", { class: "stake-label", text: t("PRE_RACE_BET_PLACE") }),
        stepper(bets.placeStake, (n) => { bets.placeStake = n; render(); }, 0, bets.placeIdx == null ? 0 : run!.budget)
      ])
    ]);

    content.replaceChildren(
      rosterHost,
      el("section", { class: "track-preview" }, [
        el("div", {
          class: "track-thumb",
          style: { backgroundImage: `url(${trackTile(track.surface)})` }
        }, [track.isBoss ? el("span", { class: "boss-flag", text: t("BOSS_TAG") }) : null]),
        el("div", { class: "track-meta" }, [
          el("div", { class: "track-name", text: t(track.nameKey) }),
          el("div", { class: "track-tags" }, [
            el("span", { class: "chip", text: t(`SURFACE_${track.surface.toUpperCase()}`) }),
            el("span", { class: "chip", text: `💧 ${Math.round(track.humidity * 100)}%` }),
            el("span", { class: "chip", text: `🔆 ${Math.round(track.temperature * 100)}%` })
          ])
        ])
      ]),
      el("div", { class: "odds-list" }, rows),
      stakes
    );
  }
  render();

  return shell({
    title: `${t("LABEL_RACE")} ${run.raceIndex + 1}/${run.racesTotal}`,
    right: el("span", { class: "budget-pill", text: `${t("LABEL_BUDGET")}: ${coin(run.budget)}` }),
    body: [eventBanner, content],
    actions: [
      button(t("PRE_RACE_START"), () => {
        app.race = { odds, bets };
        app.go(raceScreen);
      }, { primary: true })
    ]
  });
}
