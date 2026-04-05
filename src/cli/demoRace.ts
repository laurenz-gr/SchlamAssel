#!/usr/bin/env node
/**
 * Spielbarer MVP: Terminal-Demo – ein Rennen, Quoten, Beispiel-Wetten, Auszahlung.
 * Aufruf: npm run demo
 * Optional: SEED=123 npm run demo
 */
import type { RaceParticipant, TrackProfile } from "../domain/types.js";
import { simulateRace } from "../sim/simulateRace.js";
import { displayDecimalOdds, estimateWinProbabilities } from "../betting/odds.js";
import { settleBets, type Bet } from "../betting/settlement.js";
import { buildPostMortem } from "../meta/postMortem.js";

const track: TrackProfile = {
  id: "demo_moos",
  length: "mittel",
  humidity: 0.72,
  substrate: "Moos",
  narrowness: 0.35,
  hazardDensity: 0.4,
  tags: ["nass", "mulm"],
};

const participants: RaceParticipant[] = [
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

const seed = Number(process.env.SEED ?? "42");

const probs = estimateWinProbabilities(participants, track);
const result = simulateRace({ track, participants, seed });

console.log("\n=== SchlamAssel – Demo-Rennen ===\n");
console.log(`Strecke: ${track.id} | Feuchtigkeit ${(track.humidity * 100).toFixed(0)}% | Substrat: ${track.substrate}`);
console.log(`Seed: ${seed} (SEED=… setzen für anderes Ergebnis)\n`);

console.log("Quoten (heuristisch, vor dem Rennen):");
for (const p of participants) {
  const pWin = probs[p.id]!;
  console.log(`  ${p.name.padEnd(10)} Sieg ~${(pWin * 100).toFixed(1)}%  Quote ${displayDecimalOdds(pWin)}`);
}

console.log("\n--- Rennverlauf (kompakt) ---\n");
for (const e of result.log) {
  const top = [...participants]
    .map((p) => ({ id: p.id, name: p.name, d: e.deltas[p.id] ?? 0 }))
    .sort((a, b) => b.d - a.d);
  const deltaStr = top.map((x) => `${x.name}:${x.d >= 0 ? "+" : ""}${x.d}`).join("  ");
  console.log(`S${e.segmentIndex + 1} [${e.segmentKind}] ${e.eventLabel}`);
  console.log(`    ${deltaStr}`);
  if (e.notes.length) console.log(`    → ${e.notes[0]}`);
}

console.log("\n--- Endergebnis (Punkte / Reihenfolge) ---\n");
for (const id of result.finalOrder) {
  const p = participants.find((x) => x.id === id)!;
  console.log(`  ${p.name.padEnd(10)} ${result.scores[id]!.toFixed(1)} Pkt`);
}

const bankroll = 100;
const stake = 10;
const pick = participants[1]!; // Korkix als Beispiel
const oddsWin = displayDecimalOdds(probs[pick.id]!);
const bets: Bet[] = [
  { kind: "win", participantId: pick.id, stake, oddsAtPlacement: oddsWin },
  {
    kind: "place",
    participantId: participants[2]!.id,
    stake: 5,
    oddsAtPlacement: 1.8,
  },
];

const { totalPayout, results } = settleBets(bets, result.finalOrder);
const net = totalPayout - bets.reduce((s, b) => s + b.stake, 0);

console.log("\n--- Beispiel-Wetten (fest im Demo-Skript) ---\n");
for (const r of results) {
  const name = participants.find((p) => p.id === r.bet.participantId)!.name;
  console.log(
    `  ${r.bet.kind.toUpperCase()} ${name} Einsatz ${r.bet.stake} @${r.bet.oddsAtPlacement} → ${r.won ? "TREFFER" : "nix"} Auszahlung ${r.payout.toFixed(2)}`,
  );
}
console.log(`\n  Netto diese Runde: ${net >= 0 ? "+" : ""}${net.toFixed(2)} (Start-Bankroll nur illustrativ: ${bankroll})`);

const focus = participants[0]!;
console.log("\n--- Post-Mortem (Fokus: Glibber) ---\n");
for (const line of buildPostMortem({ track, participant: focus, log: result.log, finalOrder: result.finalOrder })) {
  console.log(`  • ${line}`);
}

console.log("\nNächste Schritte: UI, eigene Eingaben, Shop-Loop – siehe GDD.\n");
