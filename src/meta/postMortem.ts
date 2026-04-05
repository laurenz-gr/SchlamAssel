import type { RaceLogEntry, RaceParticipant, TrackProfile } from "../domain/types.js";

export function buildPostMortem(args: {
  track: TrackProfile;
  participant: RaceParticipant;
  log: RaceLogEntry[];
  finalOrder: string[];
}): string[] {
  const lines: string[] = [];
  const rank = args.finalOrder.indexOf(args.participant.id) + 1;
  lines.push(`Platz ${rank} von ${args.finalOrder.length} für ${args.participant.name}.`);

  if (args.track.humidity > 0.6 && args.participant.archetype === "Trocken_Resistent") {
    lines.push("Hohe Feuchtigkeit – dein Trocken-Typ hatte weniger Boden unter den Beinen.");
  }
  if (args.track.humidity > 0.55 && args.participant.archetype === "Feuchtigkeitsliebhaber") {
    lines.push("Die feuchte Bahn hätte zu deinen Stärken passen können – andere Events haben dominiert.");
  }

  const predator = args.log.filter((e) => e.eventId === "vogelschatten");
  for (const e of predator) {
    const d = e.deltas[args.participant.id] ?? 0;
    if (d < -1) {
      lines.push(`Vogelschatten (Segment ${e.segmentIndex + 1}): Instinkt war entscheidend.`);
    }
  }

  const tunnel = args.log.find((e) => e.eventId === "tunnel_spalt");
  if (tunnel && args.participant.archetype !== "Tunnel_Assel") {
    const d = tunnel.deltas[args.participant.id] ?? 0;
    if (d < 0) {
      lines.push("Tunnel-Spalt: Nur Tunnel-Asseln holen hier den Shortcut.");
    }
  }

  if (lines.length < 3) {
    lines.push("Tipp: Grip und Segment-Typ (Gerade/Kurve/…) im Log mit deinen Stats vergleichen.");
  }

  return lines.slice(0, 4);
}
