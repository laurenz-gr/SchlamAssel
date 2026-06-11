import deContent from "./data/generated/strings.de.json";
import enContent from "./data/generated/strings.en.json";
import { loadSettings, saveSettings } from "./state/persistence";

export type Locale = "de" | "en";

type Dict = Record<string, string>;

// UI-Strings pflegen wir hier (Content-Strings kommen aus dem Godot-Export).
const UI: Record<Locale, Dict> = {
  de: {
    APP_TITLE: "SchlamAssel",
    APP_TAGLINE: "Assel-Rennen & Wetten",
    MENU_NEW_RUN: "Neuer Lauf",
    MENU_CONTINUE: "Fortsetzen",
    MENU_LANGUAGE: "EN",
    STABLE_TITLE: "Wähle deine Assel",
    STABLE_HINT: "Deine Assel trainierst du im Lauf. Auf sie kannst du auch wetten.",
    COMMON_BACK: "Zurück",
    COMMON_START_RUN: "Lauf starten",
    LABEL_BUDGET: "Budget",
    LABEL_RACE: "Rennen",
    LABEL_YOUR_ASSEL: "Deine Assel",
    LABEL_FAVORITE: "Favorit",
    OFFER_TITLE: "Rennangebot wählen",
    OFFER_HINT: "Wähle das nächste Meeting. Riskantere Angebote bringen etwas Startgeld.",
    OFFER_SAFE: "Sicheres Meeting",
    OFFER_BALANCED: "Ausgewogenes Meeting",
    OFFER_RISKY: "Riskantes Meeting",
    OFFER_BOSS: "Finale",
    OFFER_SAFE_DESC: "Solide Strecke, kein Bonus.",
    OFFER_BALANCED_DESC: "Etwas wilder, +1 T Startgeld.",
    OFFER_RISKY_DESC: "Unruhige Bahn, +2 T Startgeld.",
    OFFER_BOSS_DESC: "Letztes Rennen. Keine Ausreden.",
    OFFER_CHOOSE: "Dieses Rennen wählen",
    OFFER_BONUS: "Bonus",
    PRE_RACE_BET_WIN: "Siegwette",
    PRE_RACE_BET_PLACE: "Platzwette",
    PRE_RACE_STAKE: "Einsatz",
    PRE_RACE_NO_BET: "keine",
    PRE_RACE_START: "Rennen starten",
    PRE_RACE_ODDS: "Quoten",
    PRE_RACE_PICK_WIN: "Sieg-Tipp",
    PRE_RACE_PICK_PLACE: "Platz-Tipp",
    RACE_GO: "Los!",
    RESULT_TITLE: "Zieleinlauf",
    RESULT_PAYOUT: "Auszahlung",
    RESULT_STAKE: "Einsatz",
    RESULT_NET: "Bilanz",
    RESULT_CONTINUE: "Weiter",
    RESULT_TO_SHOP: "Zum Shop",
    BET_HIT: "getroffen",
    BET_MISS: "daneben",
    SHOP_TITLE: "Werkstatt",
    SHOP_SKIP: "Überspringen",
    SHOP_BUY: "Kaufen",
    SHOP_OWNED: "Gekauft",
    SHOP_TOO_EXPENSIVE: "Zu teuer",
    SHOP_NEXT_RACE: "Nächstes Rennen",
    SHOP_LINE_TITLE: "Linienkorridor",
    SHOP_LINE_DESC: "+0,45 Kurve für deine Assel",
    SHOP_TEMPO_TITLE: "Mini-Sprint",
    SHOP_TEMPO_DESC: "+0,35 Tempo für deine Assel",
    SHOP_BANK_TITLE: "Sponsor-Deckel",
    SHOP_BANK_DESC: "+2 Budget",
    SHOP_STAM_TITLE: "Feuchtepuffer",
    SHOP_STAM_DESC: "+0,4 Ausdauer für deine Assel",
    END_WIN_TITLE: "Lauf geschafft!",
    END_BANKRUPT_TITLE: "Pleite",
    END_WIN_TEXT: "Du hast alle Rennen überstanden.",
    END_BANKRUPT_TEXT: "Das Budget ist aufgebraucht.",
    END_FINAL_BUDGET: "Endbudget",
    END_BACK_MENU: "Zum Menü",
    POS_PLACE: "Platz",
    UNIT_COIN: "T",
    RACE_COPY_CHANCE_FAVORITE: "Top-Chance",
    RACE_COPY_CHANCE_CONTENDER: "aussichtsreich",
    RACE_COPY_CHANCE_OUTSIDER: "Außenseiter",
    RACE_COPY_CHANCE_LONGSHOT: "Langschuss",
    RACE_COPY_FIT_STRONG: "Strecke liegt ihr",
    RACE_COPY_FIT_OK: "Strecke passt ok",
    RACE_COPY_FIT_WEAK: "Strecke schwierig",
    EVENT_DROP: "Wassertropfen",
    EVENT_HEAT: "Lampenhitze",
    EVENT_GRAVEL: "Kiesfeld",
    EVENT_FOOD: "Futterkrümel",
    EVENT_PACK: "Pulk",
    EVENT_DRAFT: "Windschatten",
    BOSS_TAG: "Boss",
    BOSS_PHASE: "Phase",
    SURFACE_MOSS: "Moos",
    SURFACE_BARK: "Rinde",
    SURFACE_GRAVEL: "Kies",
    SURFACE_CARDBOARD: "Karton",
    SURFACE_LAMP_ARENA: "Lampe"
  },
  en: {
    APP_TITLE: "SchlamAssel",
    APP_TAGLINE: "Woodlouse racing & betting",
    MENU_NEW_RUN: "New run",
    MENU_CONTINUE: "Continue",
    MENU_LANGUAGE: "DE",
    STABLE_TITLE: "Pick your woodlouse",
    STABLE_HINT: "You train your woodlouse during the run. You can also bet on it.",
    COMMON_BACK: "Back",
    COMMON_START_RUN: "Start run",
    LABEL_BUDGET: "Budget",
    LABEL_RACE: "Race",
    LABEL_YOUR_ASSEL: "Your woodlouse",
    LABEL_FAVORITE: "Favorite",
    OFFER_TITLE: "Choose race offer",
    OFFER_HINT: "Pick the next meeting. Riskier offers add a little starting money.",
    OFFER_SAFE: "Safe meeting",
    OFFER_BALANCED: "Balanced meeting",
    OFFER_RISKY: "Risky meeting",
    OFFER_BOSS: "Finale",
    OFFER_SAFE_DESC: "Solid track, no bonus.",
    OFFER_BALANCED_DESC: "A little wilder, +1 C starting money.",
    OFFER_RISKY_DESC: "Restless track, +2 C starting money.",
    OFFER_BOSS_DESC: "Final race. No excuses.",
    OFFER_CHOOSE: "Choose this race",
    OFFER_BONUS: "Bonus",
    PRE_RACE_BET_WIN: "Win bet",
    PRE_RACE_BET_PLACE: "Place bet",
    PRE_RACE_STAKE: "Stake",
    PRE_RACE_NO_BET: "none",
    PRE_RACE_START: "Start race",
    PRE_RACE_ODDS: "Odds",
    PRE_RACE_PICK_WIN: "Win pick",
    PRE_RACE_PICK_PLACE: "Place pick",
    RACE_GO: "Go!",
    RESULT_TITLE: "Finish",
    RESULT_PAYOUT: "Payout",
    RESULT_STAKE: "Stake",
    RESULT_NET: "Net",
    RESULT_CONTINUE: "Continue",
    RESULT_TO_SHOP: "To shop",
    BET_HIT: "hit",
    BET_MISS: "missed",
    SHOP_TITLE: "Workshop",
    SHOP_SKIP: "Skip",
    SHOP_BUY: "Buy",
    SHOP_OWNED: "Owned",
    SHOP_TOO_EXPENSIVE: "Too pricey",
    SHOP_NEXT_RACE: "Next race",
    SHOP_LINE_TITLE: "Line corridor",
    SHOP_LINE_DESC: "+0.45 cornering for your woodlouse",
    SHOP_TEMPO_TITLE: "Mini sprint",
    SHOP_TEMPO_DESC: "+0.35 speed for your woodlouse",
    SHOP_BANK_TITLE: "Sponsor cap",
    SHOP_BANK_DESC: "+2 budget",
    SHOP_STAM_TITLE: "Moisture buffer",
    SHOP_STAM_DESC: "+0.4 stamina for your woodlouse",
    END_WIN_TITLE: "Run complete!",
    END_BANKRUPT_TITLE: "Bankrupt",
    END_WIN_TEXT: "You survived every race.",
    END_BANKRUPT_TEXT: "Your budget ran out.",
    END_FINAL_BUDGET: "Final budget",
    END_BACK_MENU: "To menu",
    POS_PLACE: "Place",
    UNIT_COIN: "C",
    RACE_COPY_CHANCE_FAVORITE: "Top chance",
    RACE_COPY_CHANCE_CONTENDER: "contender",
    RACE_COPY_CHANCE_OUTSIDER: "outsider",
    RACE_COPY_CHANCE_LONGSHOT: "long shot",
    RACE_COPY_FIT_STRONG: "Track suits it",
    RACE_COPY_FIT_OK: "Track is okay",
    RACE_COPY_FIT_WEAK: "Track is tough",
    EVENT_DROP: "Water drop",
    EVENT_HEAT: "Lamp heat",
    EVENT_GRAVEL: "Gravel patch",
    EVENT_FOOD: "Food crumbs",
    EVENT_PACK: "Pack",
    EVENT_DRAFT: "Slipstream",
    BOSS_TAG: "Boss",
    BOSS_PHASE: "Phase",
    SURFACE_MOSS: "Moss",
    SURFACE_BARK: "Bark",
    SURFACE_GRAVEL: "Gravel",
    SURFACE_CARDBOARD: "Cardboard",
    SURFACE_LAMP_ARENA: "Lamp"
  }
};

const CONTENT: Record<Locale, Dict> = {
  de: deContent as Dict,
  en: enContent as Dict
};

let current: Locale = loadSettings().locale;

export function getLocale(): Locale {
  return current;
}

export function setLocale(locale: Locale): void {
  current = locale;
  saveSettings({ locale });
  document.documentElement.lang = locale;
}

export function toggleLocale(): Locale {
  setLocale(current === "de" ? "en" : "de");
  return current;
}

/** Übersetzt einen Schlüssel: UI -> Content -> Schlüssel selbst als Fallback. */
export function t(key: string): string {
  return UI[current][key] ?? CONTENT[current][key] ?? UI.de[key] ?? key;
}
