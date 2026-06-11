import type { Surface } from "../domain/types";

const BASE = import.meta.env.BASE_URL;

export function asset(path: string): string {
  return BASE + "assets/" + path.replace(/^\//, "");
}

export function asselSprite(id: string): string {
  return asset(`assels/${id}_idle.png`);
}

const TILE_BY_SURFACE: Record<Surface, string> = {
  moss: "moss_oval_tile",
  bark: "cork_spiral_tile",
  gravel: "gravel_channel_tile",
  cardboard: "cardboard_sprint_tile",
  lamp_arena: "lamp_track_tile"
};

export function trackTile(surface: Surface): string {
  return asset(`tracks/${TILE_BY_SURFACE[surface] ?? "moss_oval_tile"}.png`);
}
