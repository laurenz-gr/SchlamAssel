import type { Training } from "./runState";

export type StableChoiceId = "sprint" | "corners" | "stamina";

export const STABLE_CHOICES: StableChoiceId[] = ["sprint", "corners", "stamina"];

export function emptyTraining(): Training {
  return { speed: 0, acceleration: 0, stamina: 0, cornering: 0 };
}

/** Port aus Godot RunState.apply_stable_choice — Werte pro Trainingswahl. */
export function applyStableChoice(training: Training, choice: StableChoiceId): void {
  switch (choice) {
    case "sprint":
      training.acceleration += 0.7;
      training.speed += 0.35;
      break;
    case "corners":
      training.cornering += 0.8;
      break;
    case "stamina":
      training.stamina += 0.9;
      break;
  }
}

export interface TrainingChip {
  labelKey: string;
  value: string;
}

/** Knappe Trainings-Chips für Stall-UI (nur positive Werte). */
export function trainingDisplayChips(training: Training): TrainingChip[] {
  const chips: TrainingChip[] = [];
  if (training.speed >= 0.2) {
    chips.push({ labelKey: "STABLE_CHIP_SPEED", value: `+${training.speed.toFixed(1)}` });
  }
  if (training.acceleration >= 0.2) {
    chips.push({ labelKey: "STABLE_CHIP_ACCEL", value: `+${training.acceleration.toFixed(1)}` });
  }
  if (training.cornering >= 0.2) {
    chips.push({ labelKey: "STABLE_CHIP_CORNER", value: `+${training.cornering.toFixed(1)}` });
  }
  if (training.stamina >= 0.2) {
    chips.push({ labelKey: "STABLE_CHIP_STAMINA", value: `+${training.stamina.toFixed(1)}` });
  }
  return chips;
}
