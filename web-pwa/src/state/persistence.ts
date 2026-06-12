import type { RunState, Training } from "./runState";
import { withRunDefaults } from "./runState";

/** Gespeicherter Run (v1 mit globalem `training` oder v2 mit Stall). */
type SavedRunPayload = Partial<Omit<RunState, "version">> & {
  version?: 1 | 2;
  training?: Training;
  finished?: boolean;
};

const RUN_KEY = "schlamassel_pwa_run_v1";
const SETTINGS_KEY = "schlamassel_pwa_settings_v1";

export interface Settings {
  locale: "de" | "en";
}

const DEFAULT_SETTINGS: Settings = { locale: "de" };

function safeGet(key: string): string | null {
  try {
    return localStorage.getItem(key);
  } catch {
    return null;
  }
}

function safeSet(key: string, value: string): void {
  try {
    localStorage.setItem(key, value);
  } catch {
    /* localStorage nicht verfügbar (Private Mode) -> still ignorieren */
  }
}

function safeRemove(key: string): void {
  try {
    localStorage.removeItem(key);
  } catch {
    /* ignore */
  }
}

export function loadSettings(): Settings {
  const raw = safeGet(SETTINGS_KEY);
  if (!raw) return { ...DEFAULT_SETTINGS };
  try {
    const parsed = JSON.parse(raw) as Partial<Settings>;
    return { locale: parsed.locale === "en" ? "en" : "de" };
  } catch {
    return { ...DEFAULT_SETTINGS };
  }
}

export function saveSettings(settings: Settings): void {
  safeSet(SETTINGS_KEY, JSON.stringify(settings));
}

export function loadRun(): RunState | null {
  const raw = safeGet(RUN_KEY);
  if (!raw) return null;
  try {
    const parsed = JSON.parse(raw) as SavedRunPayload;
    const version = parsed.version;
    if (parsed && (version === 1 || version === 2) && !parsed.finished) {
      return withRunDefaults(parsed as RunState & { training?: Training; version?: number });
    }
    return null;
  } catch {
    return null;
  }
}

export function saveRun(run: RunState): void {
  safeSet(RUN_KEY, JSON.stringify(run));
}

export function clearRun(): void {
  safeRemove(RUN_KEY);
}
