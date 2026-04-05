import type { RaceParticipant, RaceLogEntry, SegmentKind, TrackProfile } from "../domain/types.js";
import { createRng } from "./rng.js";
import { pickEvent, shouldBlockPredatorNext } from "./eventPicker.js";
import { resolveEvent } from "./resolveEvent.js";

function segmentCount(length: TrackProfile["length"]): number {
  switch (length) {
    case "kurz":
      return 6;
    case "mittel":
      return 9;
    case "lang":
      return 12;
    default:
      return 9;
  }
}

function segmentKindForIndex(i: number, total: number): SegmentKind {
  if (i === total - 1) return "Schluss";
  const cycle: SegmentKind[] = ["Gerade", "Kurve", "Hindernis", "Gruppe", "Umwelt", "Spezial"];
  return cycle[i % cycle.length]!;
}

export interface SimulateRaceResult {
  seed: number;
  finalOrder: string[];
  scores: Record<string, number>;
  log: RaceLogEntry[];
}

export function simulateRace(args: {
  track: TrackProfile;
  participants: RaceParticipant[];
  seed: number;
}): SimulateRaceResult {
  const rng = createRng(args.seed);
  const scores: Record<string, number> = {};
  for (const p of args.participants) scores[p.id] = 0;

  const log: RaceLogEntry[] = [];
  const n = segmentCount(args.track.length);
  let blockPredator = false;

  for (let i = 0; i < n; i++) {
    const segmentKind = segmentKindForIndex(i, n);
    const event = pickEvent({
      segmentKind,
      track: args.track,
      participants: args.participants,
      rng,
      blockPredatorNext: blockPredator,
    });
    blockPredator = shouldBlockPredatorNext(event);

    const { deltas, notes } = resolveEvent(event, args.participants, args.track, rng);
    for (const p of args.participants) {
      scores[p.id] += deltas[p.id] ?? 0;
    }

    log.push({
      segmentIndex: i,
      segmentKind,
      eventId: event.id,
      eventLabel: event.label,
      deltas,
      notes: [...notes],
    });
  }

  const finalOrder = [...args.participants]
    .sort((a, b) => scores[b.id]! - scores[a.id]!)
    .map((p) => p.id);

  return {
    seed: args.seed,
    finalOrder,
    scores,
    log,
  };
}
