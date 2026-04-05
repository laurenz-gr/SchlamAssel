import type { RaceEventDef } from "../domain/types.js";

export const EVENTS: RaceEventDef[] = [
  {
    id: "feuchte_furche",
    label: "Feuchte Furche",
    segmentKinds: ["Gerade"],
    telegraphSegments: 0,
    severity: "low",
    category: "terrain",
  },
  {
    id: "moos_kurve",
    label: "Moos-Abschnitt",
    segmentKinds: ["Kurve"],
    telegraphSegments: 0,
    severity: "low",
    category: "terrain",
  },
  {
    id: "kieselrutsch",
    label: "Kieselrutsch",
    segmentKinds: ["Hindernis"],
    telegraphSegments: 1,
    severity: "mid",
    category: "hazard",
  },
  {
    id: "tunnel_spalt",
    label: "Tunnel-Spalt",
    segmentKinds: ["Spezial"],
    telegraphSegments: 1,
    severity: "mid",
    category: "shortcut",
  },
  {
    id: "vogelschatten",
    label: "Vogelschatten",
    segmentKinds: ["Umwelt"],
    telegraphSegments: 2,
    severity: "high",
    category: "predator",
  },
  {
    id: "rempler_konvoi",
    label: "Rempler-Konvoi",
    segmentKinds: ["Gruppe"],
    telegraphSegments: 0,
    severity: "low",
    category: "group",
  },
  {
    id: "ziellinie_sprint",
    label: "Ziellinie-Sprint",
    segmentKinds: ["Schluss"],
    telegraphSegments: 1,
    severity: "mid",
    category: "finish",
  },
];

export function eventById(id: string): RaceEventDef | undefined {
  return EVENTS.find((e) => e.id === id);
}
