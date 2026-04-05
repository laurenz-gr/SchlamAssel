import type { RaceEventDef, RaceParticipant, TrackProfile } from "../domain/types.js";
import { createRng } from "./rng.js";

type Rng = ReturnType<typeof createRng>;

export function resolveEvent(
  event: RaceEventDef,
  participants: RaceParticipant[],
  track: TrackProfile,
  rng: Rng,
): { deltas: Record<string, number>; notes: string[] } {
  const deltas: Record<string, number> = {};
  const notes: string[] = [];

  for (const p of participants) deltas[p.id] = 0;

  switch (event.id) {
    case "feuchte_furche": {
      for (const p of participants) {
        let d = 0.3 + p.stats.grip * 0.08;
        if (p.archetype === "Feuchtigkeitsliebhaber") d += 1.2;
        if (track.humidity > 0.6) d += 0.4;
        deltas[p.id] = Math.round(d * 10) / 10;
      }
      notes.push("Feuchte Furche: Feucht-Typen und Grip zählen.");
      break;
    }
    case "moos_kurve": {
      for (const p of participants) {
        let d = 0.5 + p.stats.grip * 0.12;
        if (p.archetype === "Trocken_Resistent") d -= 0.4;
        deltas[p.id] = Math.round(d * 10) / 10;
      }
      notes.push("Moos-Kurve: Grip-Fokus.");
      break;
    }
    case "kieselrutsch": {
      for (const p of participants) {
        const stability = (p.stats.grip + p.stats.mass) / 20;
        const slip = rng.next();
        if (slip > stability) {
          deltas[p.id] = -2;
          notes.push(`${p.name} rutscht auf Kieseln.`);
        } else {
          deltas[p.id] = 0.5;
        }
      }
      break;
    }
    case "tunnel_spalt": {
      for (const p of participants) {
        if (p.archetype === "Tunnel_Assel") {
          deltas[p.id] = 3;
          notes.push(`${p.name} nutzt den Tunnel-Shortcut.`);
        } else {
          deltas[p.id] = -0.5;
        }
      }
      break;
    }
    case "vogelschatten": {
      for (const p of participants) {
        const save = p.stats.instinct / 12 + rng.next() * 0.35;
        if (save >= 0.55) {
          deltas[p.id] = 0.2;
          notes.push(`${p.name} entwischt dem Schatten.`);
        } else {
          deltas[p.id] = -4;
          notes.push(`${p.name} erstarrt kurz – Vogelschatten!`);
        }
      }
      break;
    }
    case "rempler_konvoi": {
      for (const p of participants) {
        if (p.archetype === "Schubser" || p.stats.mass >= 6) deltas[p.id] = 1.5;
        else if (p.stats.mass <= 3) deltas[p.id] = -1;
        else deltas[p.id] = 0.3;
      }
      notes.push("Rempler-Konvoi: Masse und Schubser zählen.");
      break;
    }
    case "ziellinie_sprint": {
      for (const p of participants) {
        const burst = p.stats.sprint * 0.45 + p.stats.endurance * 0.25;
        deltas[p.id] = Math.round(burst * 10) / 10;
      }
      notes.push("Ziellinie: Sprint + Ausdauer.");
      break;
    }
    default: {
      for (const p of participants) deltas[p.id] = 0;
      notes.push("Unbekanntes Event – keine Änderung.");
    }
  }

  return { deltas, notes };
}
