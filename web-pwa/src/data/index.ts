import asselsJson from "./generated/assels.json";
import tracksJson from "./generated/tracks.json";
import traitsJson from "./generated/traits.json";
import upgradesJson from "./generated/upgrades.json";
import type { Assel, Track, Trait, Upgrade } from "../domain/types";

export const ASSELS: Assel[] = asselsJson as Assel[];
export const TRACKS: Track[] = tracksJson as Track[];
export const TRAITS: Trait[] = traitsJson as Trait[];
export const UPGRADES: Upgrade[] = upgradesJson as Upgrade[];

export const traitByKey = new Map<string, Trait>(TRAITS.map((t) => [t.key, t]));

export function asselTraits(a: Assel): Trait[] {
  return a.traits
    .map((k) => traitByKey.get(k))
    .filter((t): t is Trait => t != null);
}

export function trackById(id: string): Track | undefined {
  return TRACKS.find((t) => t.id === id);
}

export function upgradeById(id: string): Upgrade | undefined {
  return UPGRADES.find((u) => u.id === id);
}

export const bossTrack: Track | undefined = TRACKS.find((t) => t.isBoss);
export const standardTracks: Track[] = TRACKS.filter((t) => !t.isBoss);
