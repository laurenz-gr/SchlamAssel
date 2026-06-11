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
