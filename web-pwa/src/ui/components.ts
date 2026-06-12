import { el } from "./dom";
import { asselSprite } from "./assets";
import type { Assel } from "../domain/types";
import { t } from "../i18n";

export function asselAvatar(a: Assel, size = 44): HTMLElement {
  return el("img", {
    class: "assel-avatar",
    src: asselSprite(a.id),
    alt: t(a.nameKey),
    width: size,
    height: size,
    loading: "lazy"
  });
}

export function coin(amount: number): string {
  return `${amount} ${t("UNIT_COIN")}`;
}

/** Kompakte horizontale Roster-Leiste für Stall-/Pre-Race-Einsatzwahl. */
export function rosterStrip(
  assels: Assel[],
  indexes: number[],
  activeIndex: number,
  onSelect: (index: number) => void
): HTMLElement {
  const strip = el("div", { class: "roster-strip" }, [
    el("span", { class: "roster-strip-label", text: t("LABEL_DEPLOYMENT") })
  ]);
  for (const i of indexes) {
    const a = assels[i];
    if (!a) continue;
    const chip = el(
      "button",
      {
        class: "roster-chip" + (i === activeIndex ? " active" : ""),
        type: "button",
        title: t(a.nameKey),
        onclick: () => onSelect(i)
      },
      [asselAvatar(a, 36)]
    );
    strip.append(chip);
  }
  return strip;
}
