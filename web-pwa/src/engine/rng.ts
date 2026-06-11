/**
 * Deterministischer RNG (LCG, wie der Web-Prototyp/Godot-Seeded-RNG).
 * Gleicher Seed => gleiches Rennen (testbar, reproduzierbar).
 */
export class Rng {
  private state: number;

  constructor(seed = Date.now()) {
    this.state = (seed >>> 0) || 1;
  }

  /** 0..1 */
  next(): number {
    this.state = (Math.imul(1664525, this.state) + 1013904223) >>> 0;
    return this.state / 0x100000000;
  }

  /** min..max (Float) */
  range(min: number, max: number): number {
    return min + (max - min) * this.next();
  }

  pick<T>(arr: readonly T[]): T {
    return arr[Math.floor(this.next() * arr.length)];
  }
}

/** Stabiler Seed aus Run-Seed + Renn-Index (jedes Rennen eigener, aber reproduzierbarer Verlauf). */
export function raceSeed(runSeed: number, raceIndex: number): number {
  return (Math.imul(runSeed >>> 0, 2654435761) ^ Math.imul(raceIndex + 1, 40503)) >>> 0;
}
