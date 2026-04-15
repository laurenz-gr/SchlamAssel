const app = document.getElementById("app");

const PARTICIPANT_SPRITES = {
  moosblitz: "/assets/assels/moosblitz_idle.png",
  korkkarl: "/assets/assels/kork_karl_idle.png",
  kieskaethe: "/assets/assels/kies_kaethe_idle.png",
  kugelmax: "/assets/assels/kugelmax_idle.png"
};

const TRACK_TEXTURES = {
  moos: "/assets/tracks/moss_oval_tile.png",
  kork: "/assets/tracks/cork_spiral_tile.png",
  karton: "/assets/tracks/cardboard_sprint_tile.png",
  kies: "/assets/tracks/gravel_channel_tile.png"
};

const EVENT_DEFS = [
  { id: "water", label: "Wasser", icon: "/assets/race/event_water.png" },
  { id: "heat", label: "Hitze", icon: "/assets/race/event_lamp_beam.png" },
  { id: "pack", label: "Pulk", icon: "/assets/race/event_bird_shadow.png" },
  { id: "food", label: "Krümel", icon: "/assets/race/event_crumbs.png" },
  { id: "gravel", label: "Kies", icon: "/assets/race/event_gravel.png" }
];

class Rng {
  constructor(seed = Date.now()) {
    this.state = seed >>> 0;
  }
  next() {
    this.state = (1664525 * this.state + 1013904223) >>> 0;
    return this.state / 0x100000000;
  }
  range(min, max) {
    return min + (max - min) * this.next();
  }
  pick(arr) {
    return arr[Math.floor(this.next() * arr.length)];
  }
}

const PARTICIPANTS_BASE = [
  { id: "moosblitz", name: "Moosblitz", speed: 6.2, accel: 6.0, stamina: 5.2, corner: 4.9, trait: "Feuchtefokus" },
  { id: "korkkarl", name: "Kork Karl", speed: 5.3, accel: 5.1, stamina: 6.5, corner: 6.2, trait: "Korklinie" },
  { id: "kieskaethe", name: "Kies Käthe", speed: 6.0, accel: 5.4, stamina: 5.7, corner: 5.6, trait: "Grip" },
  { id: "kugelmax", name: "Kugelmax", speed: 6.4, accel: 6.6, stamina: 4.7, corner: 4.4, trait: "Early Push" }
];

const TRACKS = [
  { id: "moos", name: "Feuchtes Moosoval", moisture: 0.78, heat: 0.34, turns: 6, eventRate: 0.42 },
  { id: "kork", name: "Korkspirale", moisture: 0.41, heat: 0.48, turns: 8, eventRate: 0.36 },
  { id: "karton", name: "Schuhkarton Sprint", moisture: 0.32, heat: 0.56, turns: 4, eventRate: 0.29 },
  { id: "kies", name: "Kiesrinne", moisture: 0.26, heat: 0.61, turns: 5, eventRate: 0.33 }
];

/** Startbudget pro Run — gleicher Wert in `resetRun` und für Run-Ende-Vergleich. */
const START_BUDGET = 12;

/** Kurz-Onboarding im Hauptmenü: localStorage wenn möglich, sonst nur diese Session merken. */
const ONBOARDING_STORAGE_KEY = "schlamassel_web_onboarding_v1";
let onboardingDismissedThisSession = false;

function hasSeenOnboarding() {
  try {
    return localStorage.getItem(ONBOARDING_STORAGE_KEY) === "1";
  } catch {
    return onboardingDismissedThisSession;
  }
}

function setOnboardingSeen() {
  try {
    localStorage.setItem(ONBOARDING_STORAGE_KEY, "1");
  } catch {
    onboardingDismissedThisSession = true;
  }
}

const UPGRADES = [
  {
    id: "line",
    title: "Linienkorridor",
    text: "+0.45 Kurve",
    price: 3,
    apply: (s) => withPlayerStats(s, (p) => (p.corner += 0.45))
  },
  {
    id: "tempo",
    title: "Mini-Sprint",
    text: "+0.35 Speed",
    price: 3,
    apply: (s) => withPlayerStats(s, (p) => (p.speed += 0.35))
  },
  {
    id: "bank",
    title: "Sponsor-Deckel",
    text: "+2 Budget",
    price: 4,
    apply: (s) => (s.budget += 2)
  },
  {
    id: "stam",
    title: "Feuchtepuffer",
    text: "+0.4 Stamina",
    price: 3,
    apply: (s) => withPlayerStats(s, (p) => (p.stamina += 0.4))
  }
];

const state = {
  rng: new Rng(20260409),
  raceIndex: 0,
  racesTotal: 3,
  budget: START_BUDGET,
  playerId: "moosblitz",
  participants: PARTICIPANTS_BASE.map((p) => ({ ...p })),
  selectedTrack: null,
  bets: { winId: "moosblitz", winStake: 2, placeId: "moosblitz", placeStake: 1 },
  odds: { win: new Map(), place: new Map() },
  raceSim: null,
  result: null,
  pendingEvents: [],
  /** Gesetzt in renderPreRace; gleiche Stärken für Quoten + Rennsimulation. */
  strengthSnapshot: null,
  activeRaceToken: 0,
  screenTiming: {
    currentId: "",
    enteredAt: 0,
    history: []
  }
};

function player() {
  return state.participants.find((p) => p.id === state.playerId);
}

function formatOdds(v) {
  return `x${v.toFixed(2)}`;
}

function withPlayerStats(s, mutate) {
  const p = s.participants.find((row) => row.id === s.playerId);
  if (!p) return;
  mutate(p);
}

function markScreen(screenId) {
  const now = performance.now();
  const timing = state.screenTiming;
  if (timing.currentId && timing.enteredAt > 0) {
    timing.history.push({
      id: timing.currentId,
      ms: Math.max(0, now - timing.enteredAt),
      at: Date.now()
    });
    if (timing.history.length > 60) timing.history.shift();
  }
  timing.currentId = screenId;
  timing.enteredAt = now;
}

function formatMs(ms) {
  return `${(ms / 1000).toFixed(1)}s`;
}

function latestTimingByScreen() {
  const latest = new Map();
  for (const entry of state.screenTiming.history) {
    latest.set(entry.id, entry.ms);
  }
  return [
    ["menu", "Menü"],
    ["pre_race", "Pre-Race"],
    ["race", "Rennen"],
    ["result", "Ergebnis"],
    ["shop", "Shop"],
    ["run_end", "Run-Ende"]
  ]
    .filter(([id]) => latest.has(id))
    .map(([id, label]) => `${label}: ${formatMs(latest.get(id))}`);
}

/**
 * Stärke pro Teilnehmer inkl. Jitter. RNG: pro Assel ein Aufruf von range() → Teilnehmerzahl viele
 * Zufallswerte. Pro Rennen nur EINMAL aufrufen, Ergebnis in state.strengthSnapshot legen; Quoten
 * und prepareRaceSimulation nutzen dieselben Zeilen (kein zweiter Jitter-Lauf).
 */
function computeStrength(track) {
  const rows = [];
  for (const p of state.participants) {
    const fitMoisture = 1 - Math.abs(track.moisture - (0.25 + p.stamina / 10));
    const fitHeat = 1 - Math.abs(track.heat - (0.2 + p.speed / 11));
    const base = p.speed * 1.4 + p.accel * 1.15 + p.stamina + p.corner * 1.1;
    const fit = (fitMoisture + fitHeat) * 1.9;
    const jitter = state.rng.range(-0.9, 0.9);
    rows.push({ id: p.id, score: Math.max(1.2, base + fit + jitter) });
  }
  return rows;
}

function recomputeOddsFromRows(rows) {
  const total = rows.reduce((s, r) => s + r.score, 0);
  state.odds.win.clear();
  state.odds.place.clear();
  for (const r of rows) {
    const p = r.score / total;
    const winOdds = Math.max(1.2, 0.93 / p);
    const placeP = Math.min(0.9, p + 0.22);
    const placeOdds = Math.max(1.08, 0.86 / placeP);
    state.odds.win.set(r.id, winOdds);
    state.odds.place.set(r.id, placeOdds);
  }
}

function topPlaceSlots() {
  return state.participants.length >= 5 ? 3 : 2;
}

function settle(order) {
  const winner = order[0];
  const placeSlots = topPlaceSlots();
  const placeWinners = new Set(order.slice(0, placeSlots));
  const winHit = state.bets.winStake > 0 && state.bets.winId === winner;
  const placeHit = state.bets.placeStake > 0 && placeWinners.has(state.bets.placeId);

  let payout = 0;
  if (winHit) payout += state.bets.winStake * state.odds.win.get(state.bets.winId);
  if (placeHit) payout += state.bets.placeStake * state.odds.place.get(state.bets.placeId);

  return {
    winner,
    placeSlots,
    winHit,
    placeHit,
    payout: Math.floor(payout),
    net: Math.floor(payout) - (state.bets.winStake + state.bets.placeStake)
  };
}

function card(content) {
  return `<div class="card">${content}</div>`;
}

function renderHeader(title) {
  app.innerHTML = `
    <div class="header">
      <h1>${title}</h1>
      <div class="badges">
        <div class="badge">Rennen ${state.raceIndex + 1}/${state.racesTotal}</div>
        <div class="badge">Budget ${state.budget}</div>
      </div>
    </div>
  `;
}

function renderMainMenu() {
  markScreen("menu");
  renderHeader("SchlamAssel Browser");
  const onboardingCard =
    hasSeenOnboarding() ?
      ""
    : card(`
    <h3 class="onboarding-title">Kurz & klar</h3>
    <ul class="onboarding-list">
      <li>Budget deckelt deine Sieg- und Platz-Einsätze.</li>
      <li>Assel wählen, Quoten lesen, Einsätze setzen, dann „Rennen starten“.</li>
      <li>Nach dem Rennen folgen Ergebnis und Shop — ${state.racesTotal} Rennen pro Run.</li>
    </ul>
    <div class="controls">
      <button type="button" id="onboardingDismiss" class="primary">Verstanden</button>
    </div>
  `);
  app.innerHTML += onboardingCard;
  app.innerHTML += card(`
    <p>Nächstes Rennen als direkter Slot. Kein Node-Path, kein Wizard.</p>
    <div class="controls">
      <button id="startRun" class="primary">Neuen Run starten</button>
      <button id="seedBtn" class="secondary">Neue Seed</button>
    </div>
  `);
  const dismissBtn = document.getElementById("onboardingDismiss");
  if (dismissBtn) {
    dismissBtn.onclick = () => {
      setOnboardingSeen();
      renderMainMenu();
    };
  }
  document.getElementById("startRun").onclick = () => {
    resetRun();
    renderPreRace();
  };
  document.getElementById("seedBtn").onclick = () => {
    state.rng = new Rng(Math.floor(Math.random() * 0xffffffff));
    renderMainMenu();
  };
}

function resetRun() {
  state.raceIndex = 0;
  state.budget = START_BUDGET;
  state.playerId = PARTICIPANTS_BASE[0].id;
  state.participants = PARTICIPANTS_BASE.map((p) => ({ ...p }));
  state.result = null;
  state.bets = {
    winId: PARTICIPANTS_BASE[0].id,
    winStake: 2,
    placeId: PARTICIPANTS_BASE[0].id,
    placeStake: 1
  };
  state.strengthSnapshot = null;
}

function selectedTrackForRace() {
  const idx = (state.raceIndex + Math.floor(state.rng.next() * TRACKS.length)) % TRACKS.length;
  return { ...TRACKS[idx] };
}

function participantOptions(selectedId) {
  return state.participants
    .map((p) => `<option value="${p.id}" ${p.id === selectedId ? "selected" : ""}>${p.name}</option>`)
    .join("");
}

function renderPreRace() {
  markScreen("pre_race");
  state.selectedTrack = selectedTrackForRace();
  state.strengthSnapshot = computeStrength(state.selectedTrack);
  recomputeOddsFromRows(state.strengthSnapshot);

  const p = player();
  if (state.bets.winId === "") state.bets.winId = p.id;
  if (state.bets.placeId === "") state.bets.placeId = p.id;

  renderHeader("Pre-Race");
  app.innerHTML += card(`
    <div class="row">
      <div class="col">
        <h3>${state.selectedTrack.name}</h3>
        <div class="muted">Feuchte ${(state.selectedTrack.moisture * 100).toFixed(0)}% | Hitze ${(state.selectedTrack.heat * 100).toFixed(0)}% | Kurven ${state.selectedTrack.turns}</div>
      </div>
      <div class="col">
        <label>Deine Assel</label>
        <select id="playerSel">${participantOptions(state.playerId)}</select>
      </div>
    </div>
  `);

  const rows = state.participants
    .map((r) => {
      const win = state.odds.win.get(r.id);
      const place = state.odds.place.get(r.id);
      const me = r.id === state.playerId ? "<span class='good'>Dein Pick</span>" : "";
      return `<tr><td>${r.name}</td><td>${r.trait}</td><td>${formatOdds(win)}</td><td>${formatOdds(place)}</td><td>${me}</td></tr>`;
    })
    .join("");

  app.innerHTML += card(`
    <div class="odds-table-wrap">
      <table class="odds-table">
        <thead><tr><th align="left">Assel</th><th align="left">Trait</th><th align="left">Sieg</th><th align="left">Platz</th><th></th></tr></thead>
        <tbody>${rows}</tbody>
      </table>
    </div>
    <p class="odds-scroll-hint muted">Schmale Anzeige: Tabelle seitlich scrollen.</p>
  `);

  app.innerHTML += card(`
    <div class="row">
      <div class="col">
        <h3>Wetten</h3>
        <div class="controls">
          <label>Sieg</label>
          <select id="winSel">${participantOptions(state.bets.winId)}</select>
          <input id="winStake" type="number" min="0" max="${state.budget}" value="${state.bets.winStake}" />
        </div>
        <div class="controls">
          <label>Platz</label>
          <select id="placeSel">${participantOptions(state.bets.placeId)}</select>
          <input id="placeStake" type="number" min="0" max="${state.budget}" value="${state.bets.placeStake}" />
        </div>
      </div>
      <div class="col">
        <h3>Start</h3>
        <div class="log" id="preRaceHint">Wähle Assel + Einsätze. Dann Start.</div>
        <div class="muted stake-budget" id="stakeBudgetLine"></div>
        <div class="controls">
          <button id="raceStart" class="primary">Rennen starten</button>
          <button id="toMenu" class="secondary">Zurück</button>
        </div>
      </div>
    </div>
  `);

  document.getElementById("playerSel").onchange = (e) => {
    state.playerId = e.target.value;
    if (!state.bets.winId) state.bets.winId = state.playerId;
    if (!state.bets.placeId) state.bets.placeId = state.playerId;
    renderPreRace();
  };

  const syncStakeInputsFromState = () => {
    const wEl = document.getElementById("winStake");
    const pEl = document.getElementById("placeStake");
    if (wEl) wEl.value = String(state.bets.winStake);
    if (pEl) pEl.value = String(state.bets.placeStake);
  };

  const refreshStakeFeedback = () => {
    const w0 = state.bets.winStake;
    const p0 = state.bets.placeStake;
    clampBetsToBudget();
    const clamped = w0 !== state.bets.winStake || p0 !== state.bets.placeStake;
    syncStakeInputsFromState();
    const hint = document.getElementById("preRaceHint");
    const line = document.getElementById("stakeBudgetLine");
    if (!hint || !line) return;
    const total = state.bets.winStake + state.bets.placeStake;
    const rest = state.budget - total;
    line.textContent = `Eingesetzt: ${total} · Verbleibend: ${rest}`;
    hint.textContent = clamped
      ? "Einsatz angepasst: Summe darf dein Budget nicht überschreiten."
      : "Wähle Assel + Einsätze. Dann Start.";
  };

  document.getElementById("winSel").onchange = (e) => {
    state.bets.winId = e.target.value;
    refreshStakeFeedback();
  };
  document.getElementById("placeSel").onchange = (e) => {
    state.bets.placeId = e.target.value;
    refreshStakeFeedback();
  };
  const onStakeInput = (e) => {
    const id = e.target.id;
    const v = Math.max(0, Number(e.target.value) || 0);
    if (id === "winStake") state.bets.winStake = v;
    else state.bets.placeStake = v;
    refreshStakeFeedback();
  };
  document.getElementById("winStake").addEventListener("input", onStakeInput);
  document.getElementById("placeStake").addEventListener("input", onStakeInput);
  document.getElementById("winStake").addEventListener("change", onStakeInput);
  document.getElementById("placeStake").addEventListener("change", onStakeInput);

  refreshStakeFeedback();

  document.getElementById("toMenu").onclick = renderMainMenu;
  // Erweiterungspunkt: optional 0/0-Einsatz abfangen (Hinweis oder Sperre) — nicht Teil von Phase B.
  document.getElementById("raceStart").onclick = () => {
    clampBetsToBudget();
    syncStakeInputsFromState();
    const totalStake = state.bets.winStake + state.bets.placeStake;
    if (totalStake > state.budget) {
      document.getElementById("preRaceHint").textContent = "Einsatz höher als Budget.";
      refreshStakeFeedback();
      return;
    }
    state.budget -= totalStake;
    renderRace();
  };
}

/** Sieg- und Platz-Einsatz so begrenzen, dass Summe ≤ Budget und jeder Wert ≤ Budget. */
// Erweiterungspunkt: hier oder bei Stake-Input Ganzzahl erzwingen (z. B. Math.floor) — nicht Teil von Phase B.
function clampBetsToBudget() {
  const b = state.budget;
  let w = Math.max(0, Math.min(state.bets.winStake, b));
  let p = Math.max(0, Math.min(state.bets.placeStake, b));
  if (w + p <= b) {
    state.bets.winStake = w;
    state.bets.placeStake = p;
    return;
  }
  w = Math.min(w, b);
  p = Math.min(p, b - w);
  if (p < 0) p = 0;
  if (w + p > b) w = Math.max(0, b - p);
  state.bets.winStake = w;
  state.bets.placeStake = p;
}

function prepareRaceSimulation() {
  const strengths = state.strengthSnapshot;
  // Erweiterungspunkt: bei fehlendem Snapshot UI-Fallback statt throw, falls je ein zweiter Aufrufpfad entsteht.
  if (!strengths || strengths.length === 0) {
    throw new Error("prepareRaceSimulation: strengthSnapshot fehlt — renderPreRace muss zuerst laufen.");
  }
  const baseSpeedById = new Map();
  for (const s of strengths) {
    const normalized = s.score / 30;
    const basePerSec = 0.034 + normalized * 0.018;
    baseSpeedById.set(s.id, Math.max(0.02, basePerSec));
  }
  const progress = new Map(state.participants.map((p) => [p.id, 0]));
  const startedAt = performance.now();
  return {
    baseSpeedById,
    progress,
    finishedAt: new Map(),
    liveEffects: [],
    startedAt,
    lastTickAt: startedAt,
    durationMs: 20500 + state.rng.range(-1200, 1700),
    ended: false
  };
}

function pruneEffects(sim, now) {
  sim.liveEffects = sim.liveEffects.filter((effect) => effect.until > now);
}

function multiplierFor(sim, id, now) {
  pruneEffects(sim, now);
  let out = 1;
  for (const effect of sim.liveEffects) {
    if (effect.id === id) out *= effect.multiplier;
  }
  return out;
}

function rankingFor(sim) {
  return [...state.participants]
    .map((p) => ({ id: p.id, v: sim.progress.get(p.id) }))
    .sort((a, b) => {
      if (b.v !== a.v) return b.v - a.v;
      const aFinish = sim.finishedAt.get(a.id) ?? Number.POSITIVE_INFINITY;
      const bFinish = sim.finishedAt.get(b.id) ?? Number.POSITIVE_INFINITY;
      if (aFinish !== bFinish) return aFinish - bFinish;
      return (sim.baseSpeedById.get(b.id) || 0) - (sim.baseSpeedById.get(a.id) || 0);
    });
}

function applyRaceEvent(sim, ranking, now) {
  const ev = state.rng.pick(EVENT_DEFS);
  if (ev.id === "water") {
    const target = ranking[0]?.id;
    if (!target) return { ...ev, text: "Wasser im Feld." };
    sim.progress.set(target, Math.max(0, sim.progress.get(target) - 0.035));
    return { ...ev, text: `Wasser: ${target} verliert Linie.` };
  }
  if (ev.id === "heat") {
    const slowed = state.participants.filter((p) => p.stamina < 5.6).map((p) => p.id);
    if (slowed.length === 0) return { ...ev, text: "Hitze ohne klaren Effekt." };
    for (const id of slowed) sim.liveEffects.push({ id, multiplier: 0.9, until: now + 2600 });
    return { ...ev, text: `Hitze: ${slowed.length} Asseln kurz gebremst.` };
  }
  if (ev.id === "pack") {
    const target = ranking[ranking.length - 1]?.id;
    if (!target) return { ...ev, text: "Pulk ohne Ziel." };
    sim.progress.set(target, Math.min(1, sim.progress.get(target) + 0.03));
    return { ...ev, text: `Pulk: ${target} bekommt Schub.` };
  }
  if (ev.id === "food") {
    const target = state.rng.pick(state.participants).id;
    sim.liveEffects.push({ id: target, multiplier: 1.16, until: now + 1700 });
    return { ...ev, text: `Krümel: ${target} pusht kurz.` };
  }
  const target = state.rng.pick(state.participants).id;
  sim.progress.set(target, Math.max(0, sim.progress.get(target) - 0.025));
  return { ...ev, text: `Kies: ${target} rutscht weg.` };
}

function renderRace() {
  markScreen("race");
  const raceToken = ++state.activeRaceToken;
  state.pendingEvents = [];
  state.raceSim = prepareRaceSimulation();
  renderHeader("Rennen läuft");

  const lanes = state.participants
    .map(
      (p, idx) => `
      <div class="lane" data-lane="${idx}">
        <div class="runner" id="runner-${p.id}" style="left:2%">
          <img class="runner-sprite" src="${PARTICIPANT_SPRITES[p.id] || ""}" alt="" />
          <span>${p.name}</span>
        </div>
      </div>`
    )
    .join("");

  const trackTexture = TRACK_TEXTURES[state.selectedTrack?.id] || "";
  app.innerHTML += card(`
    <div class="track" style="background-image:url('${trackTexture}')">
      <div class="finish"></div>
      ${lanes}
    </div>
    <div class="events" id="raceEvents"></div>
  `);

  app.innerHTML += card(`
    <div class="log" id="raceLog">Startsignal. Feld sortiert sich ein.</div>
  `);

  const eventBox = document.getElementById("raceEvents");
  const log = document.getElementById("raceLog");
  const trackEventRate = state.selectedTrack?.eventRate ?? 0.3;
  const baseEventMs = Math.max(1100, 2400 - trackEventRate * 1800);
  let nextEventAt = state.raceSim.startedAt + baseEventMs;
  const MAX_EVENTS_PER_FRAME = 1;

  const tick = (now) => {
    if (raceToken !== state.activeRaceToken) return;
    const sim = state.raceSim;
    if (!sim || sim.ended) return;

    const dt = Math.max(0, Math.min(0.08, (now - sim.lastTickAt) / 1000));
    sim.lastTickAt = now;
    const t = Math.min(1, (now - sim.startedAt) / sim.durationMs);

    for (const p of state.participants) {
      const base = sim.baseSpeedById.get(p.id);
      const wave = Math.sin((now / 700) + p.speed) * 0.006;
      const current = Math.max(0.01, (base + wave) * multiplierFor(sim, p.id, now));
      const prev = sim.progress.get(p.id);
      const next = Math.min(1, prev + current * dt);
      sim.progress.set(p.id, next);
      if (next >= 1 && !sim.finishedAt.has(p.id)) sim.finishedAt.set(p.id, now);
    }

    let ranking = rankingFor(sim);
    let eventsThisFrame = 0;
    while (now >= nextEventAt && t < 0.96 && eventsThisFrame < MAX_EVENTS_PER_FRAME) {
      const ev = applyRaceEvent(sim, ranking, now);
      state.pendingEvents.push(ev);
      if (state.pendingEvents.length > 5) state.pendingEvents.shift();
      eventBox.innerHTML = state.pendingEvents
        .map((e) => `<span class="event-chip"><img src="${e.icon}" alt="" /><span>${e.label}</span></span>`)
        .join("");
      log.textContent = ev.text;
      nextEventAt += baseEventMs + state.rng.range(-350, 450);
      ranking = rankingFor(sim);
      eventsThisFrame += 1;
    }

    ranking = rankingFor(sim);

    for (const p of state.participants) {
      const el = document.getElementById(`runner-${p.id}`);
      const prog = sim.progress.get(p.id);
      const pos = 2 + prog * 88;
      el.style.left = `${Math.min(90, pos)}%`;
    }

    const allFinished = ranking.every((row) => sim.progress.get(row.id) >= 1);
    if (!allFinished && t < 1) {
      requestAnimationFrame(tick);
      return;
    }

    sim.ended = true;
    const order = ranking.map((r) => r.id);
    const finishKind = allFinished ? "goal" : "time";
    finishRace(order, finishKind);
  };

  requestAnimationFrame(tick);
}

function finishRace(order, finishKind) {
  const s = settle(order);
  state.budget += s.payout;
  state.result = { ...s, order, finishKind };
  renderResult();
}

function renderResult() {
  markScreen("result");
  const r = state.result;
  const pIdx = r.order.indexOf(state.playerId) + 1;
  const pName = state.participants.find((p) => p.id === state.playerId)?.name || "?";
  const winnerName = state.participants.find((p) => p.id === r.winner)?.name || "?";
  const fk = r.finishKind === "time" ? "time" : "goal";
  const outcomeMain = fk === "goal" ? "Ziel erreicht" : "Zeit abgelaufen";
  const outcomeSub = fk === "time" ? "Wertung nach aktuellem Stand" : "";

  renderHeader("Ergebnis");

  app.innerHTML += card(`
    <div class="result-outcome">
      <span class="outcome-badge outcome-badge--${fk}">${outcomeMain}</span>
      ${fk === "time" ? `<span class="outcome-sub muted">${outcomeSub}</span>` : ""}
    </div>
    <div class="summary">
      <div class="card"><strong>Sieger</strong><div>${winnerName}</div></div>
      <div class="card"><strong>Dein Platz</strong><div>${pIdx}</div></div>
      <div class="card"><strong>Auszahlung</strong><div class="${r.payout > 0 ? "good" : "muted"}">+${r.payout}</div></div>
      <div class="card"><strong>Netto</strong><div class="${r.net >= 0 ? "good" : "bad"}">${r.net >= 0 ? "+" : ""}${r.net}</div></div>
    </div>
  `);

  const orderLines = r.order
    .map((id, i) => `${i + 1}. ${state.participants.find((p) => p.id === id)?.name || id}`)
    .join("<br />");

  app.innerHTML += card(`
    <div class="row">
      <div class="col">
        <h3>Wetten</h3>
        <div class="result-facts">
          <div><span class="muted">Pick</span> ${pName}</div>
          <div><span class="muted">Sieg</span> ${r.winHit ? "✓" : "—"}</div>
          <div><span class="muted">Platz</span> ${r.placeHit ? "✓" : "—"}</div>
        </div>
      </div>
      <div class="col">
        <h3>Rang</h3>
        <div class="result-facts">${orderLines}</div>
      </div>
    </div>
    <div class="controls">
      <button id="toShop" class="primary">Weiter zum Shop</button>
      <button id="endRun" class="warn">Run beenden</button>
    </div>
  `);

  document.getElementById("toShop").onclick = () => {
    if (state.raceIndex >= state.racesTotal - 1) {
      renderRunEnd();
      return;
    }
    renderShop();
  };
  document.getElementById("endRun").onclick = renderRunEnd;
}

function pickShopOffers() {
  const pool = [...UPGRADES];
  const out = [];
  while (out.length < 3 && pool.length > 0) {
    const i = Math.floor(state.rng.next() * pool.length);
    out.push(pool.splice(i, 1)[0]);
  }
  return out;
}

function renderShop() {
  markScreen("shop");
  const offers = pickShopOffers();
  renderHeader("Shop");

  const cards = offers
    .map((o, i) => {
      const can = state.budget >= o.price;
      return `
      <div class="col card">
        <h3>${o.title}</h3>
        <p class="muted">${o.text}</p>
        <p class="shop-price">${o.price} Münzen</p>
        <button class="primary" data-buy="${i}" ${can ? "" : "disabled"}>${can ? "Kaufen" : "Zu knapp"}</button>
      </div>`;
    })
    .join("");

  app.innerHTML += card(`
    <div class="row">${cards}</div>
    <div class="controls">
      <button id="skipShop" class="secondary">Shop überspringen</button>
    </div>
  `);

  app.querySelectorAll("[data-buy]").forEach((btn) => {
    btn.onclick = () => {
      const idx = Number(btn.getAttribute("data-buy"));
      const o = offers[idx];
      if (state.budget < o.price) return;
      state.budget -= o.price;
      o.apply(state);
      advanceRace();
    };
  });
  document.getElementById("skipShop").onclick = advanceRace;
}

function advanceRace() {
  state.raceIndex += 1;
  if (state.raceIndex >= state.racesTotal) {
    renderRunEnd();
    return;
  }
  renderPreRace();
}

function renderRunEnd() {
  markScreen("run_end");
  renderHeader("Run beendet");
  const delta = state.budget - START_BUDGET;
  const timingLines = latestTimingByScreen();
  const showTimingDebug = new URLSearchParams(window.location.search).has("debug");
  let headline;
  if (state.budget <= 0) {
    headline = "Bankrott";
  } else if (delta > 0) {
    headline = "Plus gegenüber Start";
  } else if (delta < 0) {
    headline = "Minus gegenüber Start";
  } else {
    headline = "Unverändert zum Start";
  }
  const deltaLabel = delta === 0 ? "±0" : delta > 0 ? `+${delta}` : String(delta);
  const deltaClass = delta > 0 ? "good" : delta < 0 ? "bad" : "muted";
  const timingBlock =
    showTimingDebug &&
    `<p class="muted">Screen-Timing: ${timingLines.length > 0 ? timingLines.join(" | ") : "noch keine Daten"}</p>`;
  app.innerHTML += card(`
    <h2>${headline}</h2>
    <p>Endbudget: <strong>${state.budget}</strong> · Startbudget: ${START_BUDGET}</p>
    <p>Veränderung zum Start: <span class="${deltaClass}">${deltaLabel}</span></p>
    ${timingBlock || ""}
    <p class="muted">Danke fürs Testen der Browserversion.</p>
    <div class="controls">
      <button id="restart" class="primary">Neuen Run</button>
      <button id="menu" class="secondary">Hauptmenü</button>
    </div>
  `);
  document.getElementById("restart").onclick = () => {
    resetRun();
    renderPreRace();
  };
  document.getElementById("menu").onclick = renderMainMenu;
}

renderMainMenu();
