#!/usr/bin/env node
/**
 * Interaktives Terminal-Spiel: ein Rennen mit eigenen Wetten.
 * Aufruf: npm run play
 */
import readline from "node:readline/promises";
import { stdin as input, stdout as output } from "node:process";
import { simulateRace } from "../sim/simulateRace.js";
import { displayDecimalOdds, estimateWinProbabilities } from "../betting/odds.js";
import { settleBets, type Bet } from "../betting/settlement.js";
import { buildPostMortem } from "../meta/postMortem.js";
import { DEMO_PARTICIPANTS, DEMO_TRACK } from "./fixtures.js";
import { parseBetTarget } from "./parseBet.js";

const track = DEMO_TRACK;
const participants = DEMO_PARTICIPANTS;

/** Grobe Platz-Quote aus Sieg-Wahrscheinlichkeit (MVP). */
function placeOddsFromWinProb(winProb: number): number {
  const pPlace = Math.min(0.72, Math.max(0.18, winProb * 2.0));
  return displayDecimalOdds(pPlace, 0.05);
}

function parsePositiveNumber(s: string, fallback: number): number | null {
  const t = s.trim();
  if (t === "") return fallback;
  const n = Number(t);
  if (!Number.isFinite(n) || n <= 0) return null;
  return n;
}

function participantById(id: string) {
  return participants.find((p) => p.id === id)!;
}

async function main(): Promise<void> {
  const rl = readline.createInterface({ input, output });

  const ask = async (q: string, defaultDisplay?: string): Promise<string> => {
    const hint = defaultDisplay !== undefined ? ` [${defaultDisplay}]` : "";
    return (await rl.question(`${q}${hint}: `)).trim();
  };

  const askParticipant = async (label: string): Promise<string | null> => {
    for (let attempt = 0; attempt < 2; attempt++) {
      const raw = await ask(label);
      const parsed = parseBetTarget(raw, participants);
      if (parsed.ok) return parsed.participantId;
      console.log(parsed.reason);
    }
    return null;
  };

  try {
    console.log("\n=== SchlamAssel – Interaktives Rennen ===\n");
    console.log(`Strecke: ${track.id} | Feuchtigkeit ${(track.humidity * 100).toFixed(0)}% | Substrat: ${track.substrate}\n`);
    console.log("Teilnehmer:");
    for (const p of participants) {
      console.log(`  ${p.id}  ${p.name}  (${p.archetype})`);
    }

    const seedRaw = await ask("Seed (Zahl, Enter = 42)", "42");
    const seedNum = seedRaw === "" ? 42 : Number(seedRaw);
    if (!Number.isFinite(seedNum)) {
      console.log("Ungültiger Seed. Beende.\n");
      return;
    }
    const seed = Math.floor(seedNum);

    const probs = estimateWinProbabilities(participants, track);
    console.log("\nHeuristik vor dem Rennen:");
    for (const p of participants) {
      const pWin = probs[p.id]!;
      console.log(`  ${p.name.padEnd(10)} Sieg ~${(pWin * 100).toFixed(1)}%  Dezimalquote ${displayDecimalOdds(pWin)}`);
    }

    const winParticipantId = await askParticipant("WIN-Wette: Teilnehmer (p1–p4 oder Name)");
    if (!winParticipantId) {
      console.log("Kein gültiger Teilnehmer. Beende.\n");
      return;
    }

    const stakeWinRaw = await ask("WIN Einsatz (Enter = 10)", "10");
    const ws = parsePositiveNumber(stakeWinRaw, 10);
    if (ws === null) {
      console.log("Ungültiger Einsatz. Beende.\n");
      return;
    }
    const winStake = ws;

    const oddsWin = displayDecimalOdds(probs[winParticipantId]!);
    const bets: Bet[] = [{ kind: "win", participantId: winParticipantId, stake: winStake, oddsAtPlacement: oddsWin }];

    const placeFirst = await ask('PLACE-Wette: Teilnehmer oder „skip" (Enter = skip)', "skip");
    const skipPlace = placeFirst.toLowerCase() === "skip" || placeFirst === "";
    if (!skipPlace) {
      let placeId: string | null = null;
      let line = placeFirst;
      for (let attempt = 0; attempt < 2; attempt++) {
        const parsed = parseBetTarget(line, participants);
        if (parsed.ok) {
          placeId = parsed.participantId;
          break;
        }
        console.log(parsed.reason);
        if (attempt === 1) break;
        line = await ask('PLACE erneut oder „skip"');
        if (line.toLowerCase() === "skip" || line === "") {
          placeId = null;
          break;
        }
      }
      if (placeId) {
        const stakePlaceRaw = await ask("PLACE Einsatz (Enter = 10)", "10");
        const ps = parsePositiveNumber(stakePlaceRaw, 10);
        if (ps === null) {
          console.log("Ungültiger PLACE-Einsatz – PLACE wird ignoriert.\n");
        } else {
          const oddsPlace = placeOddsFromWinProb(probs[placeId]!);
          bets.push({ kind: "place", participantId: placeId, stake: ps, oddsAtPlacement: oddsPlace });
        }
      }
    }

    console.log("\n--- Rennstart ---\n");
    const result = simulateRace({ track, participants, seed });

    console.log("Verlauf (kompakt):");
    for (const e of result.log) {
      console.log(`  S${e.segmentIndex + 1} [${e.segmentKind}] ${e.eventLabel}`);
    }

    console.log("\nEndergebnis:");
    for (const id of result.finalOrder) {
      const p = participantById(id);
      console.log(`  ${p.name.padEnd(10)} ${result.scores[id]!.toFixed(1)} Pkt`);
    }

    const { totalPayout, results } = settleBets(bets, result.finalOrder);
    const totalStakes = bets.reduce((s, b) => s + b.stake, 0);
    const net = totalPayout - totalStakes;

    console.log("\n--- Abrechnung ---\n");
    for (const r of results) {
      const name = participantById(r.bet.participantId).name;
      console.log(
        `  ${r.bet.kind.toUpperCase()} ${name}  Einsatz ${r.bet.stake} @${r.bet.oddsAtPlacement} → ${r.won ? "TREFFER" : "nix"}  Auszahlung ${r.payout.toFixed(2)}`,
      );
    }
    console.log(`\n  Auszahlungen gesamt: ${totalPayout.toFixed(2)}  |  Netto: ${net >= 0 ? "+" : ""}${net.toFixed(2)}`);

    const winnerId = result.finalOrder[0]!;
    const focus = participants.some((p) => p.id === winParticipantId)
      ? participantById(winParticipantId)
      : participantById(winnerId);

    console.log(`\n--- Post-Mortem (${focus.name}) ---\n`);
    for (const line of buildPostMortem({ track, participant: focus, log: result.log, finalOrder: result.finalOrder })) {
      console.log(`  • ${line}`);
    }
    console.log("");
  } finally {
    rl.close();
  }
}

main().catch((e) => {
  console.error(e);
  process.exitCode = 1;
});
