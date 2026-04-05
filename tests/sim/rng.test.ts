import { describe, it, expect } from "vitest";
import { createRng } from "../../src/sim/rng.js";

describe("createRng", () => {
  it("same seed produces same sequence", () => {
    const a = createRng(42);
    const b = createRng(42);
    expect(a.next()).toBe(b.next());
    expect(a.next()).toBe(b.next());
  });
});
