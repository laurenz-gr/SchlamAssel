import { describe, expect, test } from "vitest";
import { raceReviewItems, raceReviewMoodKey } from "../src/state/raceReview";

describe("race review", () => {
  test("rewards a player win with speed, crowd, and nerve feedback", () => {
    const review = raceReviewItems({
      playerRank: 1,
      net: 4,
      eventCount: 3,
      wonBet: true
    });

    expect(review).toEqual([
      { labelKey: "RESULT_REVIEW_SPEED", value: "+3", tone: "good" },
      { labelKey: "RESULT_REVIEW_CROWD", value: "+2", tone: "good" },
      { labelKey: "RESULT_REVIEW_NERVES", value: "+2", tone: "good" }
    ]);
  });

  test("keeps poor runs readable without punishing state", () => {
    const review = raceReviewItems({
      playerRank: 5,
      net: -3,
      eventCount: 0,
      wonBet: false
    });

    expect(review).toEqual([
      { labelKey: "RESULT_REVIEW_SPEED", value: "+0", tone: "neutral" },
      { labelKey: "RESULT_REVIEW_CROWD", value: "+0", tone: "neutral" },
      { labelKey: "RESULT_REVIEW_NERVES", value: "+1", tone: "good" }
    ]);
  });

  test("chooses concise result mood copy from rank and net outcome", () => {
    expect(raceReviewMoodKey(1, 5)).toBe("RESULT_MOOD_WIN");
    expect(raceReviewMoodKey(3, 0)).toBe("RESULT_MOOD_OK");
    expect(raceReviewMoodKey(6, -2)).toBe("RESULT_MOOD_TOUGH");
  });
});
