export type Archetype =
  | "Sprinter"
  | "Kletterer"
  | "Tunnel_Assel"
  | "Schubser"
  | "Feuchtigkeitsliebhaber"
  | "Trocken_Resistent"
  | "Rudel_Assel"
  | "Panzer_Assel";

export interface Stats {
  sprint: number;
  endurance: number;
  grip: number;
  nerves: number;
  mass: number;
  instinct: number;
}

export interface RaceParticipant {
  id: string;
  name: string;
  archetype: Archetype;
  traits: string[];
  stats: Stats;
}

export type TrackLength = "kurz" | "mittel" | "lang";

export interface TrackProfile {
  id: string;
  length: TrackLength;
  /** 0–1 */
  humidity: number;
  substrate: string;
  /** 0–1 */
  narrowness: number;
  /** 0–1 */
  hazardDensity: number;
  tags: string[];
}

export type SegmentKind =
  | "Gerade"
  | "Kurve"
  | "Hindernis"
  | "Gruppe"
  | "Umwelt"
  | "Spezial"
  | "Schluss";

export type EventSeverity = "low" | "mid" | "high";

export interface RaceEventDef {
  id: string;
  label: string;
  segmentKinds: SegmentKind[];
  telegraphSegments: 0 | 1 | 2;
  severity: EventSeverity;
  category: string;
}

export interface RaceLogEntry {
  segmentIndex: number;
  segmentKind: SegmentKind;
  eventId: string;
  eventLabel: string;
  deltas: Record<string, number>;
  notes: string[];
}
