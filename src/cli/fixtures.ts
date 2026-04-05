import type { RaceParticipant, TrackProfile } from "../domain/types.js";

/** Gemeinsame Demo-Strecke für CLI (Demo + interaktives Spiel). */
export const DEMO_TRACK: TrackProfile = {
  id: "demo_moos",
  length: "mittel",
  humidity: 0.72,
  substrate: "Moos",
  narrowness: 0.35,
  hazardDensity: 0.4,
  tags: ["nass", "mulm"],
};

/** Vier feste Asseln wie in der ursprünglichen Demo. */
export const DEMO_PARTICIPANTS: RaceParticipant[] = [
  {
    id: "p1",
    name: "Glibber",
    archetype: "Feuchtigkeitsliebhaber",
    traits: [],
    stats: { sprint: 4, endurance: 6, grip: 7, nerves: 3, mass: 3, instinct: 4 },
  },
  {
    id: "p2",
    name: "Korkix",
    archetype: "Trocken_Resistent",
    traits: [],
    stats: { sprint: 6, endurance: 5, grip: 5, nerves: 2, mass: 4, instinct: 5 },
  },
  {
    id: "p3",
    name: "Mulmo",
    archetype: "Tunnel_Assel",
    traits: [],
    stats: { sprint: 5, endurance: 5, grip: 6, nerves: 4, mass: 3, instinct: 5 },
  },
  {
    id: "p4",
    name: "Panzerli",
    archetype: "Panzer_Assel",
    traits: [],
    stats: { sprint: 3, endurance: 7, grip: 6, nerves: 2, mass: 8, instinct: 3 },
  },
];
