// Port von godot/scripts/managers/race_simulator.gd (Stufe-1-Umfang).
// Tick-basierte Simulation; jeder step() = ein Tick. Gleicher Seed => gleicher Verlauf.
import type { Assel, Track, RunMods, Trait } from "../domain/types";
import { asselTraits } from "../data";
import { Rng } from "./rng";

export const TICK_SEC = 0.085;
const FINISH_LINE = 1.0;
const RACE_DURATION_SEC_MIN = 10.0;
const RACE_DURATION_SEC_MAX = 20.0;
const TRACK_LENGTH_SHORT = 80.0;
const TRACK_LENGTH_LONG = 120.0;

export type EventKind = "drop" | "heat" | "gravel" | "food" | "pack" | "draft";

const EVENT_LABEL_KEY: Record<EventKind, string> = {
  drop: "EVENT_DROP",
  heat: "EVENT_HEAT",
  gravel: "EVENT_GRAVEL",
  food: "EVENT_FOOD",
  pack: "EVENT_PACK",
  draft: "EVENT_DRAFT"
};

export interface RaceEvent {
  kind: EventKind;
  labelKey: string;
  boosted: number[];
  slowed: number[];
}

export interface Frame {
  tick: number;
  progresses: number[];
  event: RaceEvent | null;
  bossPhase: number;
  finished: boolean;
  order: number[] | null;
}

const clampf = (x: number, lo: number, hi: number) => Math.min(hi, Math.max(lo, x));
const lerpf = (a: number, b: number, t: number) => a + (b - a) * t;
const inverseLerp = (a: number, b: number, v: number) => (b === a ? 0 : (v - a) / (b - a));

export class RaceSim {
  private rng: Rng;
  private assels: Assel[];
  private traits: Trait[][];
  private track: Track;
  private run: RunMods;
  private playerIndex: number;

  private progress: number[];
  private speed: number[];
  private stamina: number[];
  private tempBoost: number[];
  private tempBoostTicks: number[];
  private hazardShield: number[];

  private tick = 0;
  private finished = false;
  private lastEventKind = "";
  private eventCooldown = 0;
  private bossPhase = 0;
  private targetSeconds = 15;
  private bossEnabled: boolean;

  constructor(assels: Assel[], track: Track, run: RunMods, playerIndex: number, seed: number) {
    this.rng = new Rng(seed);
    this.assels = assels;
    this.traits = assels.map((a) => asselTraits(a));
    this.track = track;
    this.run = run;
    this.playerIndex = playerIndex;
    this.bossEnabled = run.specialRuleFlags.includes("rule_boss_phases");

    const n = assels.length;
    this.progress = new Array(n).fill(0);
    this.speed = new Array(n).fill(0);
    this.stamina = assels.map((a) => a.stamina);
    this.tempBoost = new Array(n).fill(0);
    this.tempBoostTicks = new Array(n).fill(0);
    this.hazardShield = new Array(n).fill(0);
    for (let i = 0; i < n; i++) this.recalcSpeed(i);
    this.targetSeconds = this.computeTargetSeconds();
    if (this.bossEnabled) this.bossPhase = 1;
  }

  get targetRaceSeconds(): number {
    return this.targetSeconds;
  }

  private computeTargetSeconds(): number {
    const mean = this.speed.reduce((a, b) => a + b, 0) / this.speed.length;
    const lenClamped = clampf(this.track.length, 70, 130);
    const byTrack = lerpf(
      RACE_DURATION_SEC_MIN,
      RACE_DURATION_SEC_MAX,
      inverseLerp(TRACK_LENGTH_SHORT, TRACK_LENGTH_LONG, lenClamped)
    );
    const byAssels = byTrack * (1.0 / Math.max(0.18, mean));
    return clampf(byAssels, RACE_DURATION_SEC_MIN, RACE_DURATION_SEC_MAX);
  }

  private traitOf(i: number, key: string): Trait | undefined {
    return this.traits[i].find((t) => t.key === key);
  }

  isFinished(): boolean {
    return this.finished;
  }

  step(): Frame {
    if (this.finished) {
      return {
        tick: this.tick,
        progresses: this.progress.slice(),
        event: null,
        bossPhase: this.bossPhase,
        finished: true,
        order: this.finalOrder()
      };
    }
    this.tick += 1;
    if (this.eventCooldown > 0) this.eventCooldown -= 1;

    const variance = this.run.varianceScale;
    let eventChance = clampf(this.track.eventChance + this.run.raceTempEventChanceDelta, 0.02, 0.7);
    if (this.run.specialRuleFlags.includes("rule_blackout")) {
      eventChance = clampf(eventChance + 0.03, 0.02, 0.82);
    }
    if (this.bossEnabled) {
      if (this.bossPhase === 2) eventChance = clampf(eventChance + 0.12, 0.02, 0.85);
      else if (this.bossPhase === 3) eventChance = clampf(eventChance + 0.08, 0.02, 0.85);
      else eventChance = clampf(eventChance - 0.02, 0.02, 0.82);
    }

    let firedEvent: RaceEvent | null = null;
    if (this.eventCooldown <= 0 && this.rng.next() < eventChance * variance) {
      firedEvent = this.triggerRandomEvent();
    }

    const n = this.assels.length;
    for (let i = 0; i < n; i++) {
      if (this.tempBoostTicks[i] > 0) {
        this.tempBoostTicks[i] -= 1;
        if (this.tempBoostTicks[i] <= 0) this.tempBoost[i] = 0;
      }
      this.recalcSpeed(i);
      this.applyPackProximity(i);
      if (this.run.midRaceSprintBonus > 0 && i === this.playerIndex && this.progress[i] >= 0.5) {
        this.speed[i] += this.run.midRaceSprintBonus * 0.02;
      }
      this.applyBossPhaseTick(i);
      const stepAmt = (this.speed[i] * TICK_SEC) / this.targetSeconds;
      this.progress[i] += stepAmt * this.rng.range(0.92, 1.08) * variance;
      this.stamina[i] = Math.max(0.2, this.stamina[i] - TICK_SEC * 0.08 * this.assels[i].weight);
    }

    let leader = 0;
    for (const p of this.progress) leader = Math.max(leader, p);
    this.updateBossPhase(leader);

    if (leader >= FINISH_LINE) {
      this.finished = true;
      return {
        tick: this.tick,
        progresses: this.progress.slice(),
        event: firedEvent,
        bossPhase: this.bossPhase,
        finished: true,
        order: this.finalOrder()
      };
    }

    return {
      tick: this.tick,
      progresses: this.progress.slice(),
      event: firedEvent,
      bossPhase: this.bossPhase,
      finished: false,
      order: null
    };
  }

  private finalOrder(): number[] {
    const idxs = this.assels.map((_, i) => i);
    idxs.sort((a, b) => this.progress[b] - this.progress[a]);
    return idxs;
  }

  private recalcSpeed(i: number): void {
    const a = this.assels[i];
    const t = this.track;
    let baseSpeed = a.baseSpeed;
    let acceleration = a.acceleration;
    let stamina = this.stamina[i];
    let cornering = a.cornering;
    let moistureFitBonus = this.run.moistureFitBonus;
    if (i === this.playerIndex) {
      baseSpeed += this.run.playerTrainingSpeed;
      acceleration += this.run.playerTrainingAcceleration;
      stamina += this.run.playerTrainingStamina * 0.15;
      cornering += this.run.playerTrainingCornering;
      baseSpeed += this.run.raceTempPlayerSpeedBonus;
      cornering += this.run.raceTempPlayerCorneringBonus;
      baseSpeed += this.run.eventSpeedMod;
      acceleration += this.run.eventAccelerationMod;
      stamina += this.run.eventStaminaMod * 0.15;
      cornering += this.run.eventCorneringMod;
      moistureFitBonus += this.run.eventMoistureMod;
    }
    let spd = baseSpeed * 0.12 + acceleration * 0.06;
    spd += (a.moistureAffinity + moistureFitBonus - t.humidity) * 0.08;
    switch (t.surface) {
      case "moss":
        spd += a.surfaceAffinityMoss * 0.07;
        break;
      case "bark":
        spd += a.surfaceAffinityBark * 0.07;
        if (this.run.relicCorkTraining) spd += 0.04;
        break;
      case "gravel":
        spd += a.surfaceAffinityGravel * 0.07;
        break;
      case "cardboard":
        spd += cornering * 0.02 + acceleration * 0.02;
        break;
      default:
        spd += (a.surfaceAffinityMoss + a.surfaceAffinityBark) * 0.03;
    }
    if (t.temperature > 0.58) spd -= (1.0 - a.moistureAffinity) * 0.05;
    for (const tr of this.traits[i]) {
      if (tr.key === "lampenpanik" && t.temperature > 0.55) spd += tr.heatPenaltyMult;
      else if (tr.key === "feuchtefresser") spd += t.humidity >= 0.58 ? 0.055 : -0.04;
      else if (tr.key === "staubsprinter" && this.progress[i] < 0.25 && t.humidity < 0.45) spd += 0.06;
      else if (tr.key === "nachzuegler_turbo" && this.progress[i] > 0.66) spd += 0.065;
      else if (tr.key === "torbrecher" && this.progress[i] > 0.48 && this.progress[i] < 0.62) spd += 0.05;
      else if (tr.key === "tunnelblick" && t.surface === "cardboard") {
        spd += tr.narrowTrackBonus * 0.06;
        if (this.run.relicCorkTraining) spd += 0.018;
      } else {
        if (t.surface === "moss") spd += tr.mossAffinityBonus * 0.02;
        if (t.surface === "bark") spd += tr.barkAffinityBonus * 0.02;
        if (t.surface === "gravel") spd += tr.gravelAffinityBonus * 0.02;
      }
    }
    if (this.run.relicFogSprayer && this.traitOf(i, "mooslaeufer")) spd += t.humidity * 0.02;
    spd *= 0.65 + stamina * 0.07;
    spd += this.tempBoost[i];
    spd += this.hazardShield[i] * 0.01;
    this.speed[i] = Math.max(0.04, spd);
  }

  private applyPackProximity(i: number): void {
    const pulk = this.traitOf(i, "pulkgeist");
    if (!pulk) return;
    let close = 0;
    for (let j = 0; j < this.assels.length; j++) {
      if (j === i) continue;
      if (Math.abs(this.progress[i] - this.progress[j]) < 0.06) close += 1;
    }
    if (close > 0) this.speed[i] += pulk.packProximityBonus * 0.03 * close;
  }

  private eventCooldownTicks(): number {
    return clampf(Math.round(1.2 / TICK_SEC), 12, 18);
  }

  private pickEventKind(): EventKind {
    // Port aus run_event_system.pick_mid_race_event_kind (ohne "draft":
    // mid_draft ist im frischen Lauf nicht freigeschaltet).
    const t = this.track;
    const weights: Record<string, number> = {
      drop: 1.0 + t.humidity * 1.6,
      heat: 1.0 + t.temperature * 1.8,
      gravel: 1.0 + t.hazards * 0.45,
      food: 1.0 + t.eventChance * 2.2,
      pack: 1.0 + 0.7 + this.assels.length * 0.05
    };
    switch (t.surface) {
      case "moss":
        weights.drop += 0.9;
        break;
      case "gravel":
        weights.gravel += 1.1;
        break;
      case "cardboard":
        weights.pack += 0.6;
        break;
      case "lamp_arena":
        weights.heat += 1.3;
        break;
      default:
        break;
    }
    if (t.eventChance > 0.22) weights.pack += 0.4;
    if (t.temperature > 0.65) weights.heat += 0.5;
    if (this.lastEventKind && this.lastEventKind in weights) {
      weights[this.lastEventKind] *= 0.18;
    }
    const keys = Object.keys(weights).sort();
    let total = 0;
    for (const k of keys) total += Math.max(0.01, weights[k]);
    let r = this.rng.next() * total;
    for (const k of keys) {
      r -= Math.max(0.01, weights[k]);
      if (r <= 0) return k as EventKind;
    }
    return (keys[keys.length - 1] ?? "drop") as EventKind;
  }

  private triggerRandomEvent(): RaceEvent {
    this.eventCooldown = this.eventCooldownTicks();
    const kind = this.pickEventKind();
    this.lastEventKind = kind;
    const n = this.assels.length;
    const before = this.tempBoost.slice();
    switch (kind) {
      case "drop":
        for (let i = 0; i < n; i++) {
          if (this.assels[i].moistureAffinity > 0.55 || this.traitOf(i, "mooslaeufer")) {
            this.tempBoost[i] += 0.06;
            this.tempBoostTicks[i] = 8;
          }
        }
        break;
      case "heat":
        for (let i = 0; i < n; i++) {
          let malus = (1.0 - this.assels[i].moistureAffinity) * 0.04;
          if (this.traitOf(i, "lampenpanik")) malus *= 1.6;
          this.tempBoost[i] -= malus;
          this.tempBoostTicks[i] = Math.max(this.tempBoostTicks[i], 10);
        }
        break;
      case "gravel":
        for (let i = 0; i < n; i++) {
          let resist = 0;
          for (const tr of this.traits[i]) resist += tr.hazardResist;
          if (this.traitOf(i, "einroller")) resist += 0.5;
          if (resist < 0.35) {
            this.tempBoost[i] -= 0.03 * (1.0 - resist);
            this.tempBoostTicks[i] = Math.max(this.tempBoostTicks[i], 6);
          } else {
            this.hazardShield[i] = Math.min(1.0, this.hazardShield[i] + 0.2);
          }
        }
        break;
      case "food":
        for (let i = 0; i < n; i++) {
          const rest = this.traitOf(i, "restefresser");
          if (rest) {
            this.tempBoost[i] += 0.05 + rest.foodEventBonus * 0.02;
            this.tempBoostTicks[i] = Math.max(this.tempBoostTicks[i], 7);
          } else {
            this.tempBoost[i] -= 0.015;
            this.tempBoostTicks[i] = Math.max(this.tempBoostTicks[i], 5);
          }
        }
        break;
      case "pack": {
        const avg = this.progress.reduce((a, b) => a + b, 0) / Math.max(1, n);
        for (let i = 0; i < n; i++) {
          if (Math.abs(this.progress[i] - avg) < 0.04) {
            if (this.traitOf(i, "pulkgeist")) this.tempBoost[i] += 0.04;
            else this.tempBoost[i] -= 0.01;
            this.tempBoostTicks[i] = Math.max(this.tempBoostTicks[i], 5);
          }
        }
        break;
      }
      case "draft":
        for (let i = 0; i < n; i++) {
          let bonus = 0.012;
          if (this.traitOf(i, "pulkgeist")) bonus += 0.018;
          this.tempBoost[i] += bonus;
          this.tempBoostTicks[i] = Math.max(this.tempBoostTicks[i], 6);
        }
        break;
    }
    const boosted: number[] = [];
    const slowed: number[] = [];
    for (let i = 0; i < n; i++) {
      const delta = this.tempBoost[i] - before[i];
      if (delta > 0.001) boosted.push(i);
      else if (delta < -0.001) slowed.push(i);
    }
    return { kind, labelKey: EVENT_LABEL_KEY[kind], boosted, slowed };
  }

  private applyBossPhaseTick(i: number): void {
    if (!this.bossEnabled) return;
    if (this.bossPhase === 1) {
      if (this.assels[i].moistureAffinity >= 0.55) this.tempBoost[i] += 0.004;
    } else if (this.bossPhase === 2) {
      if (this.rng.next() < 0.05) this.tempBoost[i] += this.assels[i].cornering >= 5.0 ? 0.018 : -0.012;
    } else if (this.bossPhase === 3) {
      if (this.progress[i] > 0.7) {
        this.tempBoost[i] += this.stamina[i] >= 4.0 ? 0.02 : -0.015;
        if (i === this.playerIndex) this.tempBoost[i] += 0.01;
      }
    }
  }

  private updateBossPhase(leader: number): void {
    if (!this.bossEnabled) return;
    if (leader >= 0.67) this.bossPhase = 3;
    else if (leader >= 0.34) this.bossPhase = 2;
    else this.bossPhase = 1;
  }
}

/** Vollständige Simulation ohne Animation (für Tests/Settlement). */
export function simulateToEnd(
  assels: Assel[],
  track: Track,
  run: RunMods,
  playerIndex: number,
  seed: number
): { order: number[]; events: EventKind[] } {
  const sim = new RaceSim(assels, track, run, playerIndex, seed);
  const events: EventKind[] = [];
  let guard = 0;
  while (!sim.isFinished() && guard < 100000) {
    const f = sim.step();
    if (f.event) events.push(f.event.kind);
    if (f.finished && f.order) return { order: f.order, events };
    guard++;
  }
  const f = sim.step();
  return { order: f.order ?? assels.map((_, i) => i), events };
}
