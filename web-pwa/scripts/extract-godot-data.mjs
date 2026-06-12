// Extrahiert Godot-Daten (.tres) + Lokalisierung (.po) in web-konsumierbares JSON
// und kopiert die benoetigten Assets nach public/assets.
// Godot ist Source of Truth: bei Balancing-Aenderungen einfach `npm run extract` erneut.
import { readFileSync, writeFileSync, mkdirSync, readdirSync, statSync, copyFileSync, existsSync } from "node:fs";
import { dirname, join, resolve, basename, extname } from "node:path";
import { fileURLToPath } from "node:url";

const __dirname = dirname(fileURLToPath(import.meta.url));
const ROOT = resolve(__dirname, "..", ".."); // Repo-Root /SchlamAssel
const GODOT = join(ROOT, "godot");
const OUT = resolve(__dirname, "..", "src", "data", "generated");
const PUB_ASSETS = resolve(__dirname, "..", "public", "assets");

const SURFACE = ["moss", "bark", "gravel", "cardboard", "lamp_arena"];
const EFFECT_KIND = [
  "moisture_fit_pct",
  "next_race_budget_plus",
  "mid_race_sprint",
  "outsider_odds_bonus",
  "extra_trait_slot",
  "relic_fog_sprayer",
  "relic_lucky_moss",
  "relic_bookmaker_mistake",
  "relic_cork_training"
];

mkdirSync(OUT, { recursive: true });

function read(p) {
  return readFileSync(p, "utf8");
}

function listFiles(dir, ext) {
  if (!existsSync(dir)) return [];
  return readdirSync(dir)
    .filter((f) => f.endsWith(ext))
    .map((f) => join(dir, f));
}

// --- .tres Parser (flach, key = value) ---------------------------------------
function parseTres(text) {
  const extResources = {}; // id -> { type, path }
  const props = {};
  let inResource = false;
  for (const rawLine of text.split(/\r?\n/)) {
    const line = rawLine.trim();
    if (line.startsWith("[ext_resource")) {
      const idM = line.match(/id="?([^"\]]+)"?/);
      const pathM = line.match(/path="([^"]+)"/);
      const typeM = line.match(/type="([^"]+)"/);
      if (idM) {
        extResources[idM[1]] = {
          type: typeM ? typeM[1] : "",
          path: pathM ? pathM[1] : ""
        };
      }
      continue;
    }
    if (line.startsWith("[resource]")) {
      inResource = true;
      continue;
    }
    if (line.startsWith("[")) {
      inResource = false;
      continue;
    }
    if (!inResource) continue;
    const eq = line.indexOf("=");
    if (eq < 0) continue;
    const key = line.slice(0, eq).trim();
    const value = line.slice(eq + 1).trim();
    props[key] = value;
  }
  return { extResources, props };
}

function unquote(v) {
  if (v == null) return "";
  const m = v.match(/^"(.*)"$/);
  return m ? m[1] : v;
}

function num(v, fallback = 0) {
  if (v == null) return fallback;
  const n = parseFloat(v);
  return Number.isFinite(n) ? n : fallback;
}

function boolean(v) {
  return String(v).trim() === "true";
}

function colorToHex(v) {
  // Color(r, g, b, a) mit 0..1 Floats
  const m = String(v).match(/Color\(([^)]+)\)/);
  if (!m) return "#888888";
  const parts = m[1].split(",").map((s) => parseFloat(s.trim()));
  const to255 = (x) => Math.max(0, Math.min(255, Math.round((x || 0) * 255)));
  const [r, g, b] = parts;
  return (
    "#" +
    [to255(r), to255(g), to255(b)]
      .map((x) => x.toString(16).padStart(2, "0"))
      .join("")
  );
}

// ExtResource("2") -> id "2"
function extId(token) {
  const m = String(token).match(/ExtResource\(\s*"?([^")]+)"?\s*\)/);
  return m ? m[1] : null;
}

// res://data/traits/x.tres -> absoluter Pfad
function resPath(p) {
  return join(GODOT, p.replace(/^res:\/\//, ""));
}

// --- Traits ------------------------------------------------------------------
const traitByFile = {}; // absoluter Pfad -> trait-Objekt
const traits = [];
for (const file of listFiles(join(GODOT, "data", "traits"), ".tres")) {
  const { props } = parseTres(read(file));
  const t = {
    key: unquote(props.trait_key),
    nameKey: unquote(props.display_name),
    descKey: unquote(props.description),
    rarity: num(props.rarity, 1),
    color: colorToHex(props.placeholder_color),
    moistureScoreBonus: num(props.moisture_score_bonus),
    mossAffinityBonus: num(props.moss_affinity_bonus),
    barkAffinityBonus: num(props.bark_affinity_bonus),
    gravelAffinityBonus: num(props.gravel_affinity_bonus),
    corneringBonus: num(props.cornering_bonus),
    hazardResist: num(props.hazard_resist),
    heatPenaltyMult: num(props.heat_penalty_mult),
    narrowTrackBonus: num(props.narrow_track_bonus),
    packProximityBonus: num(props.pack_proximity_bonus),
    foodEventBonus: num(props.food_event_bonus)
  };
  traitByFile[resolve(file)] = t;
  traits.push(t);
}

// --- Asseln ------------------------------------------------------------------
const assels = [];
for (const file of listFiles(join(GODOT, "data", "assels"), ".tres")) {
  const { extResources, props } = parseTres(read(file));
  const traitKeys = [];
  if (props.traits) {
    const tokens = props.traits.match(/ExtResource\(\s*"?[^")]+"?\s*\)/g) || [];
    for (const tok of tokens) {
      const id = extId(tok);
      const ext = id != null ? extResources[id] : null;
      if (!ext || !ext.path) continue;
      const t = traitByFile[resolve(resPath(ext.path))];
      if (t) traitKeys.push(t.key);
    }
  }
  const spriteId = unquote(props.sprite_id) || basename(file, ".tres");
  assels.push({
    id: spriteId,
    nameKey: unquote(props.assel_name),
    styleKey: unquote(props.species_style),
    descKey: unquote(props.description),
    baseSpeed: num(props.base_speed, 5),
    acceleration: num(props.acceleration, 4),
    stamina: num(props.stamina, 5),
    cornering: num(props.cornering, 4),
    moistureAffinity: num(props.moisture_affinity, 0.5),
    surfaceAffinityMoss: num(props.surface_affinity_moss, 0.5),
    surfaceAffinityBark: num(props.surface_affinity_bark, 0.5),
    surfaceAffinityGravel: num(props.surface_affinity_gravel, 0.5),
    weight: num(props.weight, 1),
    rarity: num(props.rarity, 1),
    traits: traitKeys,
    color: colorToHex(props.portrait_color)
  });
}
assels.sort((a, b) => a.id.localeCompare(b.id));

// --- Strecken ----------------------------------------------------------------
const tracks = [];
for (const file of listFiles(join(GODOT, "data", "tracks"), ".tres")) {
  const { props } = parseTres(read(file));
  const surfaceIdx = num(props.surface_type, 0);
  tracks.push({
    id: basename(file, ".tres"),
    nameKey: unquote(props.track_name),
    descKey: unquote(props.description),
    length: num(props.length, 100),
    surface: SURFACE[surfaceIdx] || "moss",
    humidity: num(props.humidity, 0.5),
    temperature: num(props.temperature, 0.5),
    turnCount: num(props.turn_count, 2),
    hazards: num(props.hazards, 1),
    eventChance: num(props.event_chance, 0.15),
    visualTheme: unquote(props.visual_theme),
    isBoss: boolean(props.is_boss_track)
  });
}
tracks.sort((a, b) => Number(a.isBoss) - Number(b.isBoss) || a.id.localeCompare(b.id));

// --- Upgrades / Relikte ------------------------------------------------------
// Hinweis: Das effect_kind-Mapping (EFFECT_KIND oben) ist 1:1 zu Godot.
// Godots namensbasierte Zusatzeffekte (z. B. Condensation Jar -> Nass-Klima,
// Heat Coil -> +Druck, Bait Forceps -> +1 Budget, Moss Compass = Duplikat von
// Lucky Moss) liegen bewusst im PWA-Code (state/shop.ts), nicht im Datenexport.
// Standard-Shop-Kosten wie godot RewardGenerator._apply_default_shop_cost.
function defaultShopCost(isRelic, effectKind) {
  if (isRelic) return 3;
  if (
    effectKind === "mid_race_sprint" ||
    effectKind === "outsider_odds_bonus" ||
    effectKind === "extra_trait_slot"
  ) {
    return 2;
  }
  return 1;
}

const upgrades = [];
for (const file of listFiles(join(GODOT, "data", "upgrades"), ".tres")) {
  const { props } = parseTres(read(file));
  const isRelic = boolean(props.is_relic);
  const effectKind = EFFECT_KIND[num(props.effect_kind, 0)] || "moisture_fit_pct";
  const explicitCost = num(props.shop_cost, 0);
  upgrades.push({
    id: basename(file, ".tres"),
    nameKey: unquote(props.upgrade_name),
    descKey: unquote(props.description),
    isRelic,
    effectKind,
    effectValue: num(props.effect_value, 0),
    cost: explicitCost > 0 ? explicitCost : defaultShopCost(isRelic, effectKind),
    color: colorToHex(props.placeholder_color)
  });
}
upgrades.sort((a, b) => Number(a.isRelic) - Number(b.isRelic) || a.id.localeCompare(b.id));

// --- Lokalisierung (.po) -----------------------------------------------------
function parsePo(text) {
  const out = {};
  let curId = null;
  let curStr = null;
  let mode = null; // "id" | "str"
  const flush = () => {
    if (curId != null && curStr != null && curId !== "") out[curId] = curStr;
    curId = null;
    curStr = null;
  };
  const decode = (s) =>
    s
      .replace(/\\n/g, "\n")
      .replace(/\\t/g, "\t")
      .replace(/\\"/g, '"')
      .replace(/\\\\/g, "\\");
  for (const rawLine of text.split(/\r?\n/)) {
    const line = rawLine.trim();
    if (line.startsWith("#") || line === "") continue;
    let m;
    if ((m = line.match(/^msgid\s+"(.*)"$/))) {
      flush();
      curId = decode(m[1]);
      mode = "id";
    } else if ((m = line.match(/^msgstr\s+"(.*)"$/))) {
      curStr = decode(m[1]);
      mode = "str";
    } else if ((m = line.match(/^"(.*)"$/))) {
      const chunk = decode(m[1]);
      if (mode === "id") curId = (curId || "") + chunk;
      else if (mode === "str") curStr = (curStr || "") + chunk;
    }
  }
  flush();
  return out;
}

// Nur Content-Keys (Assel/Track/Trait) exportieren - UI-Strings pflegt i18n.ts.
function filterContentStrings(all) {
  const wanted = new Set();
  for (const a of assels) [a.nameKey, a.styleKey, a.descKey].forEach((k) => k && wanted.add(k));
  for (const t of tracks) [t.nameKey, t.descKey].forEach((k) => k && wanted.add(k));
  for (const t of traits) [t.nameKey, t.descKey].forEach((k) => k && wanted.add(k));
  for (const u of upgrades) [u.nameKey, u.descKey].forEach((k) => k && wanted.add(k));
  const out = {};
  for (const k of wanted) if (all[k] != null) out[k] = all[k];
  return out;
}

const locales = {};
for (const lang of ["de", "en"]) {
  const file = join(GODOT, "localization", `${lang}.po`);
  locales[lang] = existsSync(file) ? filterContentStrings(parsePo(read(file))) : {};
}

// --- Schreiben ---------------------------------------------------------------
const write = (name, data) =>
  writeFileSync(join(OUT, name), JSON.stringify(data, null, 2) + "\n", "utf8");

write("assels.json", assels);
write("tracks.json", tracks);
write("traits.json", traits);
write("upgrades.json", upgrades);
write("strings.de.json", locales.de);
write("strings.en.json", locales.en);

// --- Assets kopieren ---------------------------------------------------------
function copyDir(srcRel, filterFn) {
  const src = join(ROOT, "assets", srcRel);
  const dst = join(PUB_ASSETS, srcRel);
  if (!existsSync(src)) return 0;
  mkdirSync(dst, { recursive: true });
  let n = 0;
  for (const f of readdirSync(src)) {
    const sp = join(src, f);
    if (!statSync(sp).isFile()) continue;
    if (extname(f) === ".import") continue;
    if (filterFn && !filterFn(f)) continue;
    copyFileSync(sp, join(dst, f));
    n++;
  }
  return n;
}

let copied = 0;
copied += copyDir("assels", (f) => f.endsWith("_idle.png"));
copied += copyDir("tracks", (f) => f.endsWith("_tile.png"));
copied += copyDir("backgrounds", () => true);
copied += copyDir("race", () => true);
copied += copyDir("ui", () => true);

console.log(
  `extract: ${assels.length} Asseln, ${tracks.length} Strecken, ${traits.length} Traits, ` +
    `${upgrades.length} Upgrades, ` +
    `${Object.keys(locales.de).length} DE-Strings, ${Object.keys(locales.en).length} EN-Strings, ` +
    `${copied} Assets kopiert.`
);
