export interface RaceReviewInput {
  playerRank: number;
  net: number;
  eventCount: number;
  wonBet: boolean;
}

export interface RaceReviewItem {
  labelKey: string;
  value: string;
  tone: "good" | "neutral";
}

function positive(value: number): RaceReviewItem["tone"] {
  return value > 0 ? "good" : "neutral";
}

export function raceReviewItems(input: RaceReviewInput): RaceReviewItem[] {
  const speed = Math.max(0, 4 - Math.min(input.playerRank, 4));
  const crowd = input.net > 0 ? 1 + (input.wonBet ? 1 : 0) : 0;
  const nerves = 1 + (input.eventCount >= 3 ? 1 : 0);

  return [
    { labelKey: "RESULT_REVIEW_SPEED", value: `+${speed}`, tone: positive(speed) },
    { labelKey: "RESULT_REVIEW_CROWD", value: `+${crowd}`, tone: positive(crowd) },
    { labelKey: "RESULT_REVIEW_NERVES", value: `+${nerves}`, tone: "good" }
  ];
}

export function raceReviewMoodKey(playerRank: number, net: number): string {
  if (playerRank === 1) return "RESULT_MOOD_WIN";
  if (playerRank <= 3 || net >= 0) return "RESULT_MOOD_OK";
  return "RESULT_MOOD_TOUGH";
}
