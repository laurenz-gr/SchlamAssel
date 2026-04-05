import type { RaceParticipant } from "../domain/types.js";

export type ParseBetTargetResult =
  | { ok: true; participantId: string }
  | { ok: false; reason: string };

/**
 * Löst Eingaben wie p1–p4 oder Teilnehmernamen (Groß/Kleinschreibung egal) auf.
 */
export function parseBetTarget(input: string, participants: RaceParticipant[]): ParseBetTargetResult {
  const t = input.trim();
  if (!t) {
    return { ok: false, reason: "Leere Eingabe." };
  }
  const lower = t.toLowerCase();
  if (/^p[1-9]\d*$/i.test(t)) {
    const byId = participants.find((p) => p.id.toLowerCase() === lower);
    if (byId) return { ok: true, participantId: byId.id };
    return { ok: false, reason: `Unbekannte ID „${t}“.` };
  }
  const byName = participants.find((p) => p.name.toLowerCase() === lower);
  if (byName) return { ok: true, participantId: byName.id };
  const partial = participants.filter((p) => p.name.toLowerCase().includes(lower));
  if (partial.length === 1) {
    return { ok: true, participantId: partial[0]!.id };
  }
  if (partial.length > 1) {
    return {
      ok: false,
      reason: `Mehrdeutig („${t}“): ${partial.map((p) => p.name).join(", ")}.`,
    };
  }
  return { ok: false, reason: `Kein Teilnehmer zu „${t}“.` };
}
