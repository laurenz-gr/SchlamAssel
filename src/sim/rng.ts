/** Mulberry32 – deterministische Sequenz für reproduzierbare Rennen */
export function createRng(seed: number): { next: () => number } {
  let t = seed >>> 0;
  return {
    next(): number {
      t += 0x6d2b79f5;
      let x = Math.imul(t ^ (t >>> 15), 1 | t);
      x ^= x + Math.imul(x ^ (x >>> 7), 61 | x);
      return ((x ^ (x >>> 14)) >>> 0) / 4294967296;
    },
  };
}
