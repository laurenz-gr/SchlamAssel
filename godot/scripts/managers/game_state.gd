extends Node
## Globaler App-Zustand: Audio-Volumen, optionaler Master-Seed (Debug).

signal locale_changed(locale: String)
signal profile_changed()
signal ui_scale_changed(scale_factor: float)
signal ui_reduced_motion_changed(enabled: bool)

const SETTINGS_PATH := "user://settings.cfg"
const SETTINGS_SECTION := "preferences"
const SETTINGS_KEY_LOCALE := "locale"
const SETTINGS_KEY_MASTER_LINEAR := "master_volume_linear"
const SETTINGS_KEY_UI_SCALE := "ui_scale"
const SETTINGS_KEY_UI_REDUCED_MOTION := "ui_reduced_motion"
const DEFAULT_LOCALE := "de"
const SUPPORTED_LOCALES := ["de", "en"]
const PROFILE_PATH := "user://profile.cfg"
const PROFILE_SECTION := "meta"
const PROFILE_KEY_DATA := "data"
const PROFILE_VERSION := 2
const PROFILE_HISTORY_LIMIT := 8
const BASELINE_BUDGET := 18
const META_DIR := "user://meta"
const META_UNLOCKS_PATH := "user://meta/unlocks.json"
const META_STATS_PATH := "user://meta/stats.json"
const META_HISTORY_PATH := "user://meta/run_history.json"
const META_SCHEMA_VERSION := 1
const META_MANIFEST_PATH := "res://../data/meta_progression_manifest.json"
const META_UNLOCK_MANIFEST_PATH := "res://../data/unlock_manifest.json"
const META_REWARDS_MANIFEST_PATH := "res://../data/progression_rewards_manifest.json"
const TRACK_UNLOCK_ORDER := ["kork", "kies", "karton"]
const RELIC_UNLOCK_ORDER := ["relic_fog", "relic_book", "relic_cork", "relic_moss", "relic_moss_compass"]
const TRAIT_UNLOCK_ORDER := [
	"mooslaeufer",
	"einroller",
	"restefresser",
	"pulkgeist",
	"tunnelblick",
	"lampenpanik",
	"feuchtefresser",
	"aussenseiteraura",
	"staubsprinter",
	"chaosjunkie",
	"torbrecher",
	"nachzuegler_turbo",
]
const EVENT_UNLOCK_ORDER := [
	"pre_basic",
	"pre_odds",
	"mid_draft",
	"post_basic",
	"post_bonus",
	"pool_bookmaker_nights",
	"pool_terrarium_hazards",
]

@export var master_seed: int = 0
@export var use_fixed_seed: bool = false
@export var preferred_locale: String = ""
@export var master_volume_linear: float = 0.75
@export var ui_scale: float = 1.0
## Weniger UI-Bewegung (Accessibility); siehe UiMotion / docs/ui_motion_accessibility.md
@export var ui_reduced_motion: bool = false
## Dev: F10 auf Pre-Race blendet Rohzahlen zur Quotenberechnung im Odds-Panel ein.
var debug_numeric_odds_overlay: bool = false

var rng := RandomNumberGenerator.new()
var profile_stats: Dictionary = {}
var profile_unlocks: Dictionary = {}
var run_history: Array[Dictionary] = []
var meta_wallet: Dictionary = {}
var meta_unlock_state: Dictionary = {}
var last_run_reward_breakdown: Dictionary = {}
var _meta_manifest_cache: Dictionary = {}
var _unlock_manifest_cache: Dictionary = {}
var _rewards_manifest_cache: Dictionary = {}


func _ready() -> void:
	_refresh_rng()
	_load_preferences()
	_load_meta_manifests()
	_load_profile()
	_load_meta_data()
	apply_locale(_resolved_locale())
	_apply_master_volume_to_buses()


func _refresh_rng() -> void:
	if use_fixed_seed and master_seed != 0:
		rng.seed = master_seed
	else:
		rng.randomize()


func new_run_seed() -> void:
	_refresh_rng()


func apply_locale(locale: String) -> void:
	var normalized := locale.strip_edges().to_lower()
	if normalized.length() > 2:
		normalized = normalized.substr(0, 2)
	if not SUPPORTED_LOCALES.has(normalized):
		normalized = DEFAULT_LOCALE
	if preferred_locale == normalized and TranslationServer.get_locale() == normalized:
		return
	preferred_locale = normalized
	TranslationServer.set_locale(normalized)
	locale_changed.emit(normalized)


func set_locale_and_save(locale: String) -> void:
	apply_locale(locale)
	_save_preferences()


func _resolved_locale() -> String:
	if SUPPORTED_LOCALES.has(preferred_locale):
		return preferred_locale
	var system_locale := OS.get_locale_language().to_lower()
	if SUPPORTED_LOCALES.has(system_locale):
		return system_locale
	return DEFAULT_LOCALE


func _load_preferences() -> void:
	var cfg := ConfigFile.new()
	if cfg.load(SETTINGS_PATH) != OK:
		return
	preferred_locale = str(cfg.get_value(SETTINGS_SECTION, SETTINGS_KEY_LOCALE, "")).to_lower()
	master_volume_linear = clampf(float(cfg.get_value(SETTINGS_SECTION, SETTINGS_KEY_MASTER_LINEAR, 0.75)), 0.0, 1.0)
	ui_scale = clampf(float(cfg.get_value(SETTINGS_SECTION, SETTINGS_KEY_UI_SCALE, 1.0)), 0.8, 1.4)
	ui_reduced_motion = bool(cfg.get_value(SETTINGS_SECTION, SETTINGS_KEY_UI_REDUCED_MOTION, false))


func _save_preferences() -> void:
	var cfg := ConfigFile.new()
	cfg.load(SETTINGS_PATH)
	cfg.set_value(SETTINGS_SECTION, SETTINGS_KEY_LOCALE, preferred_locale)
	cfg.set_value(SETTINGS_SECTION, SETTINGS_KEY_MASTER_LINEAR, master_volume_linear)
	cfg.set_value(SETTINGS_SECTION, SETTINGS_KEY_UI_SCALE, ui_scale)
	cfg.set_value(SETTINGS_SECTION, SETTINGS_KEY_UI_REDUCED_MOTION, ui_reduced_motion)
	if cfg.save(SETTINGS_PATH) != OK:
		push_warning("GameState: Einstellungen konnten nicht gespeichert werden.")


func set_master_volume_linear_and_save(linear: float) -> void:
	master_volume_linear = clampf(linear, 0.0, 1.0)
	_apply_master_volume_to_buses()
	_save_preferences()


func set_ui_scale_and_save(scale_factor: float) -> void:
	var next := clampf(scale_factor, 0.8, 1.4)
	if is_equal_approx(next, ui_scale):
		return
	ui_scale = next
	_save_preferences()
	ui_scale_changed.emit(ui_scale)


func set_ui_reduced_motion_and_save(enabled: bool) -> void:
	if ui_reduced_motion == enabled:
		return
	ui_reduced_motion = enabled
	_save_preferences()
	ui_reduced_motion_changed.emit(ui_reduced_motion)


func _apply_master_volume_to_buses() -> void:
	var idx := AudioServer.get_bus_index("Master")
	if idx >= 0:
		AudioServer.set_bus_volume_linear(idx, master_volume_linear)


func _reset_profile_defaults() -> void:
	profile_stats = {
		"runs_total": 0,
		"runs_won": 0,
		"best_budget": BASELINE_BUDGET,
		"total_profit": 0,
		"events_seen": 0,
		"successful_bets_total": 0,
		"challenge_wins": 0,
		"total_tw_earned": 0,
		"tw_spent": 0
	}
	profile_unlocks = {
		"tracks": PackedStringArray(["kork"]),
		"relics": PackedStringArray(["relic_fog"]),
		"traits": PackedStringArray(["mooslaeufer", "einroller"]),
		"events": PackedStringArray(["pre_basic", "post_basic"])
	}
	run_history = []
	meta_wallet = {
		"tw_balance": 0,
		"lifetime_earned": 0,
		"lifetime_spent": 0
	}
	meta_unlock_state = {
		"unlocked_ids": PackedStringArray(),
		"auto_unlocked_ids": PackedStringArray(),
		"milestones": {},
		"active_challenges": PackedStringArray(),
		"active_difficulty": "difficulty.normal",
		"cosmetic_banners": []
	}
	last_run_reward_breakdown = {
		"total_tw": 0,
		"base": 0,
		"race_component": 0,
		"bet_component": 0,
		"event_component": 0,
		"placement_bonus": 0,
		"streak_breaker_bonus": 0,
		"minimum_floor_applied": false
	}


func _load_profile() -> void:
	_reset_profile_defaults()
	var cfg := ConfigFile.new()
	if cfg.load(PROFILE_PATH) != OK:
		_save_profile()
		return
	var raw: Variant = cfg.get_value(PROFILE_SECTION, PROFILE_KEY_DATA, {})
	if typeof(raw) != TYPE_DICTIONARY:
		push_warning("GameState: Profilformat ungueltig, nutze Defaults.")
		_save_profile()
		return
	_apply_profile_data(raw as Dictionary)


func _apply_profile_data(raw: Dictionary) -> void:
	var stats_raw: Dictionary = raw.get("stats", {})
	if typeof(stats_raw) == TYPE_DICTIONARY:
		profile_stats["runs_total"] = maxi(0, int(stats_raw.get("runs_total", profile_stats["runs_total"])))
		profile_stats["runs_won"] = maxi(0, int(stats_raw.get("runs_won", profile_stats["runs_won"])))
		profile_stats["best_budget"] = maxi(0, int(stats_raw.get("best_budget", profile_stats["best_budget"])))
		profile_stats["total_profit"] = int(stats_raw.get("total_profit", profile_stats["total_profit"]))
		profile_stats["events_seen"] = maxi(0, int(stats_raw.get("events_seen", profile_stats["events_seen"])))
		profile_stats["successful_bets_total"] = maxi(0, int(stats_raw.get("successful_bets_total", profile_stats["successful_bets_total"])))
		profile_stats["challenge_wins"] = maxi(0, int(stats_raw.get("challenge_wins", profile_stats["challenge_wins"])))
		profile_stats["total_tw_earned"] = maxi(0, int(stats_raw.get("total_tw_earned", profile_stats["total_tw_earned"])))
		profile_stats["tw_spent"] = maxi(0, int(stats_raw.get("tw_spent", profile_stats["tw_spent"])))

	var unlocks_raw: Dictionary = raw.get("unlocks", {})
	if typeof(unlocks_raw) == TYPE_DICTIONARY:
		profile_unlocks["tracks"] = _sanitize_unlock_array(unlocks_raw.get("tracks", []), TRACK_UNLOCK_ORDER)
		profile_unlocks["relics"] = _sanitize_unlock_array(unlocks_raw.get("relics", []), RELIC_UNLOCK_ORDER)
		profile_unlocks["traits"] = _sanitize_unlock_array(unlocks_raw.get("traits", []), TRAIT_UNLOCK_ORDER)
		profile_unlocks["events"] = _sanitize_unlock_array(unlocks_raw.get("events", []), EVENT_UNLOCK_ORDER)

	var history_raw: Variant = raw.get("history", [])
	if typeof(history_raw) == TYPE_ARRAY:
		run_history.clear()
		for item in history_raw:
			if typeof(item) == TYPE_DICTIONARY:
				run_history.append(item)
			if run_history.size() >= PROFILE_HISTORY_LIMIT:
				break


func _sanitize_unlock_array(raw_value: Variant, allowed: Array) -> PackedStringArray:
	var out := PackedStringArray()
	if typeof(raw_value) != TYPE_ARRAY:
		return out
	for item in raw_value:
		var key := str(item)
		if allowed.has(key) and not out.has(key):
			out.append(key)
	return out


func _save_profile() -> void:
	var cfg := ConfigFile.new()
	cfg.set_value(PROFILE_SECTION, PROFILE_KEY_DATA, _build_profile_data())
	if cfg.save(PROFILE_PATH) != OK:
		push_warning("GameState: Profil konnte nicht gespeichert werden.")


func _build_profile_data() -> Dictionary:
	var history_out: Array[Dictionary] = []
	for entry in run_history:
		history_out.append(entry.duplicate(true))
	return {
		"version": PROFILE_VERSION,
		"stats": profile_stats.duplicate(true),
		"unlocks": {
			"tracks": PackedStringArray(profile_unlocks.get("tracks", PackedStringArray())),
			"relics": PackedStringArray(profile_unlocks.get("relics", PackedStringArray())),
			"traits": PackedStringArray(profile_unlocks.get("traits", PackedStringArray())),
			"events": PackedStringArray(profile_unlocks.get("events", PackedStringArray()))
		},
		"history": history_out
	}


func register_run_result(won: bool, budget_end: int, reason: String, event_count: int, run_metrics: Dictionary = {}) -> PackedStringArray:
	var previous_won := bool(run_history[0].get("won", false)) if not run_history.is_empty() else false
	profile_stats["runs_total"] = int(profile_stats.get("runs_total", 0)) + 1
	if won:
		profile_stats["runs_won"] = int(profile_stats.get("runs_won", 0)) + 1
	profile_stats["best_budget"] = maxi(int(profile_stats.get("best_budget", BASELINE_BUDGET)), budget_end)
	profile_stats["total_profit"] = int(profile_stats.get("total_profit", 0)) + (budget_end - BASELINE_BUDGET)
	profile_stats["events_seen"] = int(profile_stats.get("events_seen", 0)) + maxi(0, event_count)
	profile_stats["successful_bets_total"] = int(profile_stats.get("successful_bets_total", 0)) + maxi(0, int(run_metrics.get("successful_bets", 0)))
	if bool(run_metrics.get("challenge_won", false)):
		profile_stats["challenge_wins"] = int(profile_stats.get("challenge_wins", 0)) + 1

	var runs_total := int(profile_stats.get("runs_total", 0))
	last_run_reward_breakdown = _compute_run_reward_breakdown(won, previous_won, event_count, run_metrics)
	var run_tw := int(last_run_reward_breakdown.get("total_tw", 0))
	meta_wallet["tw_balance"] = int(meta_wallet.get("tw_balance", 0)) + run_tw
	meta_wallet["lifetime_earned"] = int(meta_wallet.get("lifetime_earned", 0)) + run_tw
	profile_stats["total_tw_earned"] = int(profile_stats.get("total_tw_earned", 0)) + run_tw
	var entry: Dictionary = {
		"run_no": runs_total,
		"won": won,
		"budget_end": budget_end,
		"reason": reason,
		"events_seen": maxi(0, event_count),
		"tw_earned": run_tw,
		"timestamp": Time.get_datetime_string_from_system(false, true)
	}
	run_history.push_front(entry)
	while run_history.size() > PROFILE_HISTORY_LIMIT:
		run_history.pop_back()

	var unlocked_now := _grant_progress_unlocks(run_metrics)
	_sync_meta_unlocks_into_profile()
	_save_profile()
	_save_meta_data()
	profile_changed.emit()
	return unlocked_now


func _grant_progress_unlocks(run_metrics: Dictionary) -> PackedStringArray:
	var unlocked_now := PackedStringArray()
	var runs_total := int(profile_stats.get("runs_total", 0))
	var runs_won := int(profile_stats.get("runs_won", 0))
	var events_seen := int(profile_stats.get("events_seen", 0))

	if runs_total >= 1:
		_try_add_unlock("tracks", "kies", unlocked_now)
		_try_add_unlock("events", "pre_odds", unlocked_now)
		_try_add_unlock("traits", "restefresser", unlocked_now)
	if runs_won >= 1:
		_try_add_unlock("tracks", "karton", unlocked_now)
		_try_add_unlock("relics", "relic_book", unlocked_now)
		_try_add_unlock("events", "post_bonus", unlocked_now)
	if runs_total >= 2:
		_try_add_unlock("relics", "relic_cork", unlocked_now)
	if events_seen >= 10:
		_try_add_unlock("events", "mid_draft", unlocked_now)
	if runs_won >= 2:
		_try_add_unlock("relics", "relic_moss", unlocked_now)
		_try_add_unlock("traits", "pulkgeist", unlocked_now)

	_grant_meta_milestones(unlocked_now, run_metrics)
	_grant_auto_meta_unlocks(unlocked_now)
	return unlocked_now


func _try_add_unlock(category: String, key: String, unlocked_now: PackedStringArray) -> void:
	if not profile_unlocks.has(category):
		return
	var arr := PackedStringArray(profile_unlocks[category])
	if arr.has(key):
		return
	arr.append(key)
	profile_unlocks[category] = arr
	unlocked_now.append("%s:%s" % [category, key])


func has_unlock(category: String, key: String) -> bool:
	if not profile_unlocks.has(category):
		return false
	return PackedStringArray(profile_unlocks[category]).has(key)


func has_meta_unlock(unlock_id: String) -> bool:
	if unlock_id.strip_edges().is_empty():
		return false
	var bought := PackedStringArray(meta_unlock_state.get("unlocked_ids", PackedStringArray()))
	if bought.has(unlock_id):
		return true
	var auto := PackedStringArray(meta_unlock_state.get("auto_unlocked_ids", PackedStringArray()))
	return auto.has(unlock_id)


func is_house_rules_plus_active() -> bool:
	return str(meta_unlock_state.get("active_difficulty", "")) == "difficulty.house_rules_plus"


func get_active_challenge_ids() -> PackedStringArray:
	return PackedStringArray(meta_unlock_state.get("active_challenges", PackedStringArray()))


func localized_meta_codex_stub() -> String:
	var lines: Array[String] = [tr("UI_META_CODEX_HEADER")]
	var traits := PackedStringArray(profile_unlocks.get("traits", PackedStringArray()))
	for k in traits:
		lines.append("• %s" % k)
	lines.append(tr("UI_META_CODEX_RELICS_HEADER"))
	for k in PackedStringArray(profile_unlocks.get("relics", PackedStringArray())):
		lines.append("• %s" % k)
	lines.append(tr("UI_META_CODEX_EVENTS_HEADER"))
	for k in PackedStringArray(profile_unlocks.get("events", PackedStringArray())):
		lines.append("• %s" % k)
	var banners: Variant = meta_unlock_state.get("cosmetic_banners", [])
	if typeof(banners) == TYPE_ARRAY and (banners as Array).size() > 0:
		lines.append(tr("UI_META_CODEX_BANNERS_HEADER"))
		for b in banners as Array:
			lines.append("• %s" % str(b))
	return "\n".join(lines)


func meta_unlock_pool_preview_hint(unlock_id: String) -> String:
	if unlock_id.is_empty() or not has_meta_unlock("auto.pool_preview"):
		return ""
	match unlock_id:
		"unlock.trait_mud_rocket":
			return tr("UI_META_POOL_PREVIEW_TRAIT") % tr("UI_META_POOL_PREVIEW_FEUCHTE")
		"unlock.trait_risk_reader":
			return tr("UI_META_POOL_PREVIEW_TRAIT") % tr("UI_META_POOL_PREVIEW_QUOTE")
		"unlock.relic_ledger_clip":
			return tr("UI_META_POOL_PREVIEW_RELIC_REROLL")
		"unlock.relic_moss_compass":
			return tr("UI_META_POOL_PREVIEW_RELIC_COMPASS")
		"unlock.track_sawdust_loop":
			return tr("UI_META_POOL_PREVIEW_TRACK") % tr("UI_META_POOL_PREVIEW_KIES")
		"unlock.track_glass_bridge":
			return tr("UI_META_POOL_PREVIEW_TRACK") % tr("UI_META_POOL_PREVIEW_KARTON")
		"unlock.event_pool_bookmaker_nights":
			return tr("UI_META_POOL_PREVIEW_EVENTS_BOOKMAKER")
		"unlock.event_pool_terrarium_hazards":
			return tr("UI_META_POOL_PREVIEW_EVENTS_HAZARD")
		"unlock.bet_exacta_duo":
			return tr("UI_META_POOL_PREVIEW_BET_EXACTA")
		"unlock.bet_split_swing":
			return tr("UI_META_POOL_PREVIEW_BET_SPLIT")
		_:
			return ""


func get_purchased_challenge_ids() -> PackedStringArray:
	var out := PackedStringArray()
	for id in PackedStringArray(meta_unlock_state.get("unlocked_ids", PackedStringArray())):
		if str(id).begins_with("unlock.challenge_"):
			out.append(str(id))
	return out


func is_challenge_active(challenge_id: String) -> bool:
	return PackedStringArray(meta_unlock_state.get("active_challenges", PackedStringArray())).has(challenge_id)


func set_challenge_active(challenge_id: String, active: bool) -> void:
	var ac := PackedStringArray(meta_unlock_state.get("active_challenges", PackedStringArray()))
	if active:
		if not ac.has(challenge_id):
			ac.append(challenge_id)
	else:
		var i := ac.find(challenge_id)
		if i >= 0:
			ac.remove_at(i)
	meta_unlock_state["active_challenges"] = ac
	_save_meta_data()
	profile_changed.emit()


func _profile_append_unlock_category(category: String, key: String) -> void:
	if key.is_empty() or not profile_unlocks.has(category):
		return
	var allowed: Array = []
	match category:
		"tracks":
			allowed = TRACK_UNLOCK_ORDER
		"relics":
			allowed = RELIC_UNLOCK_ORDER
		"traits":
			allowed = TRAIT_UNLOCK_ORDER
		"events":
			allowed = EVENT_UNLOCK_ORDER
	if not allowed.is_empty() and not allowed.has(key):
		return
	var arr := PackedStringArray(profile_unlocks[category])
	if arr.has(key):
		return
	arr.append(key)
	profile_unlocks[category] = arr


func _sync_meta_unlocks_into_profile() -> void:
	for unlock_id in _iter_all_meta_unlock_ids():
		_apply_meta_unlock_id_to_profile(str(unlock_id))


func _iter_all_meta_unlock_ids() -> PackedStringArray:
	var seen: Dictionary = {}
	var out := PackedStringArray()
	for id in PackedStringArray(meta_unlock_state.get("unlocked_ids", PackedStringArray())):
		if seen.has(id):
			continue
		seen[id] = true
		out.append(id)
	for id2 in PackedStringArray(meta_unlock_state.get("auto_unlocked_ids", PackedStringArray())):
		if seen.has(id2):
			continue
		seen[id2] = true
		out.append(id2)
	return out


func _apply_meta_unlock_id_to_profile(unlock_id: String) -> void:
	match unlock_id:
		"unlock.trait_mud_rocket":
			_profile_append_unlock_category("traits", "feuchtefresser")
		"unlock.trait_risk_reader":
			_profile_append_unlock_category("traits", "aussenseiteraura")
		"unlock.relic_moss_compass":
			_profile_append_unlock_category("relics", "relic_moss_compass")
		"unlock.track_sawdust_loop":
			_profile_append_unlock_category("tracks", "kies")
		"unlock.track_glass_bridge":
			_profile_append_unlock_category("tracks", "karton")
		"unlock.event_pool_bookmaker_nights":
			_profile_append_unlock_category("events", "pool_bookmaker_nights")
		"unlock.event_pool_terrarium_hazards":
			_profile_append_unlock_category("events", "pool_terrarium_hazards")
		"unlock.cosmetic_banner_pack_a":
			_append_cosmetic_banner_ids(
				[
					"stall_banner_moos",
					"stall_banner_kork",
					"stall_banner_kies",
					"stall_banner_karton",
					"stall_banner_lampe",
					"stall_banner_arena"
				]
			)
		_:
			pass


func _append_cosmetic_banner_ids(ids: Array) -> void:
	var raw: Variant = meta_unlock_state.get("cosmetic_banners", [])
	var list: Array[String] = []
	if typeof(raw) == TYPE_ARRAY:
		for x in raw as Array:
			var s := str(x)
			if not s.is_empty() and not list.has(s):
				list.append(s)
	for id in ids:
		var sid := str(id)
		if sid.is_empty() or list.has(sid):
			continue
		list.append(sid)
	meta_unlock_state["cosmetic_banners"] = list


func unlocked_track_keys() -> PackedStringArray:
	return PackedStringArray(profile_unlocks.get("tracks", PackedStringArray()))


func unlocked_relic_keys() -> PackedStringArray:
	return PackedStringArray(profile_unlocks.get("relics", PackedStringArray()))


func unlocked_event_keys() -> PackedStringArray:
	return PackedStringArray(profile_unlocks.get("events", PackedStringArray()))


func localized_main_menu_teaser() -> String:
	var runs_total := int(profile_stats.get("runs_total", 0))
	var tw_balance := int(meta_wallet.get("tw_balance", 0))
	return tr("UI_MAIN_MENU_META_TEASER") % [runs_total, tw_balance]


func localized_meta_summary() -> String:
	var runs_total := int(profile_stats.get("runs_total", 0))
	var runs_won := int(profile_stats.get("runs_won", 0))
	var best_budget := int(profile_stats.get("best_budget", BASELINE_BUDGET))
	var winrate := (float(runs_won) / float(runs_total)) * 100.0 if runs_total > 0 else 0.0
	var tw_balance := int(meta_wallet.get("tw_balance", 0))
	return "%s\nTW: %d" % [tr("META_SUMMARY_LINE") % [runs_total, runs_won, winrate, best_budget], tw_balance]


## Kompakte Run-Statistik (ohne TW — TW steht im Header). Ohne „Runs gesamt“ — Fokus Siegquote / Best Budget / Siege.
func localized_profile_runs_line() -> String:
	var runs_total := int(profile_stats.get("runs_total", 0))
	var runs_won := int(profile_stats.get("runs_won", 0))
	var best_budget := int(profile_stats.get("best_budget", BASELINE_BUDGET))
	var winrate := (float(runs_won) / float(runs_total)) * 100.0 if runs_total > 0 else 0.0
	return tr("META_PROFILE_SNAPSHOT") % [winrate, best_budget, runs_won]


## Meta-Screen: Pool-Fortschritt + letzter Run-TW — ohne lange Historie/Codex-Rohlisten.
func localized_meta_snapshot_tagline() -> String:
	var lines: Array[String] = []
	lines.append(localized_unlock_summary())
	if not run_history.is_empty():
		var entry: Dictionary = run_history[0]
		lines.append(tr("UI_META_LAST_RUN_TW") % int(entry.get("tw_earned", 0)))
	return "\n".join(lines)


func localized_unlock_summary() -> String:
	var tracks := PackedStringArray(profile_unlocks.get("tracks", PackedStringArray())).size()
	var relics := PackedStringArray(profile_unlocks.get("relics", PackedStringArray())).size()
	var meta_unlock_count := PackedStringArray(meta_unlock_state.get("unlocked_ids", PackedStringArray())).size()
	return "%s\nMeta-Unlocks: %d" % [tr("META_UNLOCK_SUMMARY_LINE") % [tracks, TRACK_UNLOCK_ORDER.size(), relics, RELIC_UNLOCK_ORDER.size()], meta_unlock_count]


func localized_recent_history(limit: int = 3) -> String:
	if run_history.is_empty():
		return tr("META_HISTORY_EMPTY")
	var lines: Array[String] = []
	for i in mini(limit, run_history.size()):
		var entry := run_history[i]
		var status_key := "META_HISTORY_STATUS_WIN" if bool(entry.get("won", false)) else "META_HISTORY_STATUS_LOSS"
		lines.append(
			tr("META_HISTORY_LINE")
			% [
				int(entry.get("run_no", 0)),
				tr(status_key),
				int(entry.get("budget_end", 0)),
				int(entry.get("events_seen", 0))
			]
		)
		lines.append("  TW +%d" % int(entry.get("tw_earned", 0)))
	return "\n".join(lines)


func get_tw_balance() -> int:
	return maxi(0, int(meta_wallet.get("tw_balance", 0)))


func get_last_run_reward_breakdown() -> Dictionary:
	return last_run_reward_breakdown.duplicate(true)


func get_meta_unlock_shop_options(count: int = 3) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	var unlocked_ids := PackedStringArray(meta_unlock_state.get("unlocked_ids", PackedStringArray()))
	var selectable: Array = _unlock_manifest_cache.get("selectable_unlocks", [])
	for item in selectable:
		if typeof(item) != TYPE_DICTIONARY:
			continue
		var entry := item as Dictionary
		var id := str(entry.get("id", ""))
		if id.is_empty() or unlocked_ids.has(id):
			continue
		if not _unlock_condition_met(str(entry.get("unlock_condition", ""))):
			continue
		out.append(entry.duplicate(true))
	out.shuffle()
	if out.size() > maxi(1, count):
		out.resize(count)
	return out


## Alle wählbaren Meta-Freischaltungen mit Zustand — für die Meta-Progression-Ansicht (Liste, kein Shop-Reroll).
func get_meta_progression_rows() -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	var unlocked_ids := PackedStringArray(meta_unlock_state.get("unlocked_ids", PackedStringArray()))
	var selectable: Array = _unlock_manifest_cache.get("selectable_unlocks", [])
	for item in selectable:
		if typeof(item) != TYPE_DICTIONARY:
			continue
		var entry := item as Dictionary
		var id := str(entry.get("id", ""))
		if id.is_empty():
			continue
		var owned := unlocked_ids.has(id)
		var cond := str(entry.get("unlock_condition", ""))
		var condition_met := _unlock_condition_met(cond)
		var cost := maxi(0, int(entry.get("cost_tw", 0)))
		var can_purchase := condition_met and not owned and can_afford_tw(cost)
		out.append({
			"id": id,
			"entry": entry.duplicate(true),
			"owned": owned,
			"condition_met": condition_met,
			"cost_tw": cost,
			"can_purchase": can_purchase,
		})
	_sort_meta_progression_rows(out)
	return out


func _sort_meta_progression_rows(rows: Array[Dictionary]) -> void:
	rows.sort_custom(
		func(a: Dictionary, b: Dictionary) -> bool:
			var ta := _meta_progression_tier(a)
			var tb := _meta_progression_tier(b)
			if ta != tb:
				return ta < tb
			var pa := _meta_priority_sort_string(str(a.get("entry", {}).get("priority", "zzz")))
			var pb := _meta_priority_sort_string(str(b.get("entry", {}).get("priority", "zzz")))
			if pa != pb:
				return pa < pb
			var ca := int(a.get("cost_tw", 0))
			var cb := int(b.get("cost_tw", 0))
			if ca != cb:
				return ca < cb
			return str(a.get("id", "")) < str(b.get("id", ""))
	)


func _meta_progression_tier(row: Dictionary) -> int:
	if bool(row.get("owned", false)):
		return 5
	if not bool(row.get("condition_met", false)):
		return 3
	var cost := int(row.get("cost_tw", 0))
	if can_afford_tw(cost):
		return 1
	return 2


func _meta_priority_sort_string(priority: String) -> String:
	match priority:
		"must_have":
			return "0"
		"shortly_after":
			return "1"
		_:
			return "2"


func localized_meta_unlock_condition(condition: String) -> String:
	if condition.is_empty():
		return ""
	if condition.begins_with("run_count>="):
		var n := int(condition.trim_prefix("run_count>="))
		return tr("UI_META_COND_RUNS") % n
	if condition.begins_with("challenge_wins>="):
		var cw := int(condition.trim_prefix("challenge_wins>="))
		return tr("UI_META_COND_CHALLENGE_WINS") % cw
	if condition.begins_with("after_run_"):
		var ar := int(condition.trim_prefix("after_run_"))
		return tr("UI_META_COND_AFTER_RUN") % ar
	match condition:
		"milestone.first_finish":
			return tr("UI_META_COND_MILESTONE_FIRST_FINISH")
		"milestone.first_win":
			return tr("UI_META_COND_MILESTONE_FIRST_WIN")
		"milestone.system_mixer":
			return tr("UI_META_COND_MILESTONE_SYSTEM_MIXER")
		"milestone.event_veteran":
			return tr("UI_META_COND_MILESTONE_EVENT_VETERAN")
		_:
			return condition


func can_afford_tw(cost_tw: int) -> bool:
	return get_tw_balance() >= maxi(0, cost_tw)


func purchase_meta_unlock(unlock_id: String) -> bool:
	if unlock_id.strip_edges().is_empty():
		return false
	var unlock := _find_selectable_unlock(unlock_id)
	if unlock.is_empty():
		return false
	var unlocked_ids := PackedStringArray(meta_unlock_state.get("unlocked_ids", PackedStringArray()))
	if unlocked_ids.has(unlock_id):
		return false
	var cost := maxi(0, int(unlock.get("cost_tw", 0)))
	if not can_afford_tw(cost):
		return false
	unlocked_ids.append(unlock_id)
	meta_unlock_state["unlocked_ids"] = unlocked_ids
	meta_wallet["tw_balance"] = get_tw_balance() - cost
	meta_wallet["lifetime_spent"] = int(meta_wallet.get("lifetime_spent", 0)) + cost
	profile_stats["tw_spent"] = int(profile_stats.get("tw_spent", 0)) + cost
	if unlock_id == "unlock.difficulty_house_rules_plus":
		meta_unlock_state["active_difficulty"] = "difficulty.house_rules_plus"
	if unlock_id.begins_with("unlock.challenge_"):
		var ac := PackedStringArray(meta_unlock_state.get("active_challenges", PackedStringArray()))
		if not ac.has(unlock_id):
			ac.append(unlock_id)
			meta_unlock_state["active_challenges"] = ac
	_sync_meta_unlocks_into_profile()
	_save_profile()
	_save_meta_data()
	profile_changed.emit()
	return true


func localized_meta_unlock_label(unlock_id: String) -> String:
	var unlock := _find_selectable_unlock(unlock_id)
	if unlock.is_empty():
		return unlock_id
	return str(unlock.get("name", unlock_id))


func _grant_meta_milestones(unlocked_now: PackedStringArray, run_metrics: Dictionary) -> void:
	var milestones: Dictionary = meta_unlock_state.get("milestones", {})
	if typeof(milestones) != TYPE_DICTIONARY:
		milestones = {}
	var runs_total := int(profile_stats.get("runs_total", 0))
	var runs_won := int(profile_stats.get("runs_won", 0))
	var events_seen := int(profile_stats.get("events_seen", 0))
	var bet_types_used := maxi(0, int(run_metrics.get("bet_types_used", 0)))
	_try_grant_milestone(milestones, "milestone.first_finish", runs_total >= 1, 8, unlocked_now)
	_try_grant_milestone(milestones, "milestone.first_win", runs_won >= 1, 10, unlocked_now)
	_try_grant_milestone(milestones, "milestone.system_mixer", bet_types_used >= 3, 12, unlocked_now)
	_try_grant_milestone(milestones, "milestone.event_veteran", events_seen >= 20, 12, unlocked_now)
	meta_unlock_state["milestones"] = milestones


func _try_grant_milestone(milestones: Dictionary, milestone_id: String, condition: bool, reward_tw: int, unlocked_now: PackedStringArray) -> void:
	if not condition:
		return
	if bool(milestones.get(milestone_id, false)):
		return
	milestones[milestone_id] = true
	var grant := maxi(0, reward_tw)
	meta_wallet["tw_balance"] = get_tw_balance() + grant
	meta_wallet["lifetime_earned"] = int(meta_wallet.get("lifetime_earned", 0)) + grant
	profile_stats["total_tw_earned"] = int(profile_stats.get("total_tw_earned", 0)) + grant
	unlocked_now.append("meta:%s" % milestone_id)


func _grant_auto_meta_unlocks(unlocked_now: PackedStringArray) -> void:
	var arr := PackedStringArray(meta_unlock_state.get("auto_unlocked_ids", PackedStringArray()))
	var auto_unlocks: Array = _unlock_manifest_cache.get("auto_unlocks", [])
	for raw in auto_unlocks:
		if typeof(raw) != TYPE_DICTIONARY:
			continue
		var entry := raw as Dictionary
		var id := str(entry.get("id", ""))
		if id.is_empty() or arr.has(id):
			continue
		if not _unlock_condition_met(str(entry.get("unlock_condition", ""))):
			continue
		arr.append(id)
		unlocked_now.append("meta:%s" % id)
	meta_unlock_state["auto_unlocked_ids"] = arr


func _unlock_condition_met(condition: String) -> bool:
	if condition.is_empty():
		return true
	var runs_total := int(profile_stats.get("runs_total", 0))
	var challenge_wins := int(profile_stats.get("challenge_wins", 0))
	var milestones: Dictionary = meta_unlock_state.get("milestones", {})
	if condition.begins_with("run_count>="):
		return runs_total >= int(condition.trim_prefix("run_count>="))
	if condition.begins_with("challenge_wins>="):
		return challenge_wins >= int(condition.trim_prefix("challenge_wins>="))
	if condition.begins_with("after_run_"):
		return runs_total >= int(condition.trim_prefix("after_run_"))
	if condition.begins_with("milestone."):
		return bool(milestones.get(condition, false))
	return false


func _compute_run_reward_breakdown(won: bool, previous_won: bool, event_count: int, run_metrics: Dictionary) -> Dictionary:
	var base := 6
	var races_finished := maxi(0, int(run_metrics.get("races_finished", 0)))
	var successful_bets := maxi(0, int(run_metrics.get("successful_bets", 0)))
	var race_component := mini(6, races_finished)
	var bet_component := mini(4, successful_bets)
	var event_component := mini(4, int(floor(float(maxi(0, event_count)) / 2.0)))
	var placement_bonus := 5 if won else 0
	var streak_breaker_bonus := 2 if won and not previous_won and int(profile_stats.get("runs_total", 0)) > 0 else 0
	var total := base + race_component + bet_component + event_component + placement_bonus + streak_breaker_bonus
	var minimum_floor_applied := false
	if races_finished >= 2 and total < 8:
		total = 8
		minimum_floor_applied = true
	return {
		"total_tw": total,
		"base": base,
		"race_component": race_component,
		"bet_component": bet_component,
		"event_component": event_component,
		"placement_bonus": placement_bonus,
		"streak_breaker_bonus": streak_breaker_bonus,
		"minimum_floor_applied": minimum_floor_applied
	}


func _find_selectable_unlock(unlock_id: String) -> Dictionary:
	var selectable: Array = _unlock_manifest_cache.get("selectable_unlocks", [])
	for raw in selectable:
		if typeof(raw) != TYPE_DICTIONARY:
			continue
		var entry := raw as Dictionary
		if str(entry.get("id", "")) == unlock_id:
			return entry
	return {}


func _ensure_meta_dir() -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(META_DIR))


func _load_meta_manifests() -> void:
	_meta_manifest_cache = _load_json_resource(META_MANIFEST_PATH)
	_unlock_manifest_cache = _load_json_resource(META_UNLOCK_MANIFEST_PATH)
	_rewards_manifest_cache = _load_json_resource(META_REWARDS_MANIFEST_PATH)


func _load_json_resource(path: String) -> Dictionary:
	var file := FileAccess.open(path, FileAccess.READ)
	if file == null:
		# Fallback fuer spaetere Runtime-Integration im Godot-Ordner selbst.
		var fallback := path.replace("res://../data/", "res://data/")
		file = FileAccess.open(fallback, FileAccess.READ)
	if file == null:
		return {}
	var text := file.get_as_text()
	var parsed: Variant = JSON.parse_string(text)
	if typeof(parsed) != TYPE_DICTIONARY:
		return {}
	return parsed as Dictionary


func _load_meta_data() -> void:
	_ensure_meta_dir()
	var unlocks_raw := _load_json_user_file(META_UNLOCKS_PATH)
	if not unlocks_raw.is_empty():
		_apply_meta_unlocks(unlocks_raw)
	var stats_raw := _load_json_user_file(META_STATS_PATH)
	if not stats_raw.is_empty():
		_apply_meta_stats(stats_raw)
	var history_raw := _load_json_user_file(META_HISTORY_PATH)
	if not history_raw.is_empty():
		_apply_meta_history(history_raw)
	_sync_meta_unlocks_into_profile()
	_save_profile()
	_save_meta_data()


func _save_meta_data() -> void:
	_ensure_meta_dir()
	var unlocks_payload := {
		"schema_version": META_SCHEMA_VERSION,
		"updated_at_utc": Time.get_datetime_string_from_system(true, true),
		"wallet": meta_wallet.duplicate(true),
		"unlocked_ids": PackedStringArray(meta_unlock_state.get("unlocked_ids", PackedStringArray())),
		"auto_unlocked_ids": PackedStringArray(meta_unlock_state.get("auto_unlocked_ids", PackedStringArray())),
		"milestones": (meta_unlock_state.get("milestones", {}) as Dictionary).duplicate(true),
		"active_challenges": PackedStringArray(meta_unlock_state.get("active_challenges", PackedStringArray())),
		"active_difficulty": str(meta_unlock_state.get("active_difficulty", "difficulty.normal")),
		"cosmetic_banners": meta_unlock_state.get("cosmetic_banners", [])
	}
	_atomic_write_json_user_file(META_UNLOCKS_PATH, unlocks_payload)
	var stats_payload := {
		"schema_version": META_SCHEMA_VERSION,
		"updated_at_utc": Time.get_datetime_string_from_system(true, true),
		"stats": profile_stats.duplicate(true),
		"last_run_reward_breakdown": last_run_reward_breakdown.duplicate(true)
	}
	_atomic_write_json_user_file(META_STATS_PATH, stats_payload)
	var history_out: Array[Dictionary] = []
	for entry in run_history:
		history_out.append(entry.duplicate(true))
	var history_payload := {
		"schema_version": META_SCHEMA_VERSION,
		"updated_at_utc": Time.get_datetime_string_from_system(true, true),
		"runs": history_out
	}
	_atomic_write_json_user_file(META_HISTORY_PATH, history_payload)


func _apply_meta_unlocks(data: Dictionary) -> void:
	var wallet: Dictionary = data.get("wallet", {})
	if typeof(wallet) == TYPE_DICTIONARY:
		meta_wallet["tw_balance"] = maxi(0, int(wallet.get("tw_balance", meta_wallet.get("tw_balance", 0))))
		meta_wallet["lifetime_earned"] = maxi(0, int(wallet.get("lifetime_earned", meta_wallet.get("lifetime_earned", 0))))
		meta_wallet["lifetime_spent"] = maxi(0, int(wallet.get("lifetime_spent", meta_wallet.get("lifetime_spent", 0))))
	meta_unlock_state["unlocked_ids"] = _sanitize_string_array(data.get("unlocked_ids", []))
	meta_unlock_state["auto_unlocked_ids"] = _sanitize_string_array(data.get("auto_unlocked_ids", []))
	var milestones: Dictionary = data.get("milestones", {})
	meta_unlock_state["milestones"] = milestones if typeof(milestones) == TYPE_DICTIONARY else {}
	meta_unlock_state["active_challenges"] = _sanitize_string_array(data.get("active_challenges", []))
	meta_unlock_state["active_difficulty"] = str(data.get("active_difficulty", "difficulty.normal"))
	var cb_raw: Variant = data.get("cosmetic_banners", [])
	if typeof(cb_raw) == TYPE_ARRAY:
		var cb_list: Array[String] = []
		for x in cb_raw as Array:
			var sx := str(x)
			if sx.is_empty() or cb_list.has(sx):
				continue
			cb_list.append(sx)
		meta_unlock_state["cosmetic_banners"] = cb_list


func _apply_meta_stats(data: Dictionary) -> void:
	var raw_stats: Dictionary = data.get("stats", {})
	if typeof(raw_stats) == TYPE_DICTIONARY:
		for key in raw_stats.keys():
			profile_stats[key] = raw_stats[key]
	var reward: Dictionary = data.get("last_run_reward_breakdown", {})
	if typeof(reward) == TYPE_DICTIONARY:
		last_run_reward_breakdown = reward.duplicate(true)


func _apply_meta_history(data: Dictionary) -> void:
	var raw_runs: Array = data.get("runs", [])
	if typeof(raw_runs) != TYPE_ARRAY:
		return
	run_history.clear()
	for item in raw_runs:
		if typeof(item) == TYPE_DICTIONARY:
			run_history.append(item)
		if run_history.size() >= PROFILE_HISTORY_LIMIT:
			break


func _load_json_user_file(path: String) -> Dictionary:
	var file := FileAccess.open(path, FileAccess.READ)
	if file == null:
		return {}
	var parsed: Variant = JSON.parse_string(file.get_as_text())
	if typeof(parsed) != TYPE_DICTIONARY:
		return {}
	return parsed as Dictionary


func _atomic_write_json_user_file(path: String, payload: Dictionary) -> void:
	var temp_path := "%s.tmp" % path
	var text := JSON.stringify(payload, "\t")
	var file := FileAccess.open(temp_path, FileAccess.WRITE)
	if file == null:
		push_warning("GameState: konnte temporaere Datei nicht schreiben: %s" % path)
		return
	file.store_string(text)
	file.flush()
	var abs_target := ProjectSettings.globalize_path(path)
	var abs_temp := ProjectSettings.globalize_path(temp_path)
	var abs_backup := "%s.bak" % abs_target
	if FileAccess.file_exists(path):
		DirAccess.rename_absolute(abs_target, abs_backup)
	if DirAccess.rename_absolute(abs_temp, abs_target) != OK:
		push_warning("GameState: Atomic Save fehlgeschlagen fuer %s" % path)


func _sanitize_string_array(raw_value: Variant) -> PackedStringArray:
	var out := PackedStringArray()
	if typeof(raw_value) != TYPE_ARRAY:
		return out
	for item in raw_value:
		var key := str(item)
		if key.is_empty() or out.has(key):
			continue
		out.append(key)
	return out
