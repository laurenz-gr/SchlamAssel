import type { RaceEventDef, SegmentKind, TrackProfile } from "../domain/types.js";
import type { RaceParticipant } from "../domain/types.js";
import { EVENTS } from "./events.js";
import { createRng } from "./rng.js";

type Rng = ReturnType<typeof createRng>;

function weightFor(
  ev: RaceEventDef,
  track: TrackProfile,
  _participants: RaceParticipant[],
): number {
  let w = 1;
  if (ev.id === "feuchte_furche" && track.humidity > 0.55) w *= 1.8;
  if (ev.id === "vogelschatten" && track.hazardDensity > 0.4) w *= 1.4;
  if (ev.id === "tunnel_spalt" && track.tags.includes("mulm")) w *= 1.5;
  if (ev.id === "moos_kurve" && track.substrate.toLowerCase().includes("moos")) w *= 1.6;
  return w;
}

export function pickEvent(args: {
  segmentKind: SegmentKind;
  track: TrackProfile;
  participants: RaceParticipant[];
  rng: Rng;
  blockPredatorNext: boolean;
}): RaceEventDef {
  const candidates = EVENTS.filter((e) => e.segmentKinds.includes(args.segmentKind));
  let pool = candidates.filter((e) => !(args.blockPredatorNext && e.category === "predator"));
  if (pool.length === 0) pool = candidates;

  const weights = pool.map((e) => weightFor(e, args.track, args.participants));
  const sum = weights.reduce((a, b) => a + b, 0);
  let r = args.rng.next() * sum;
  for (let i = 0; i < pool.length; i++) {
    r -= weights[i]!;
    if (r <= 0) return pool[i]!;
  }
  return pool[pool.length - 1]!;
}

export function shouldBlockPredatorNext(chosen: RaceEventDef): boolean {
  return chosen.category === "predator";
}
