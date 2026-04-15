extends Node
## Laufender Run: Budget, Renn-Index, Auswahl, Modifikatoren aus Upgrades/Relikten.

signal budget_changed(new_amount: int)
signal run_ended(won: bool, reason: String)
signal resume_snapshot_changed(has_snapshot: bool)

const START_BUDGET := 12
const BROKE_STIPEND_COINS := 4
const RACES_PER_RUN := 3
const PRESSURE_MAX := 100
const ACTIVE_RUN_PATH := "user://active_run.cfg"
const ACTIVE_RUN_SECTION := "active_run"
const ACTIVE_RUN_KEY_DATA := "data"
const ACTIVE_RUN_VERSION := 1

var budget: int = START_BUDGET:
	set(v):
		budget = maxi(0, v)
		budget_changed.emit(budget)

var current_race_index: int = 0
var player_assel_index: int = 0
var selected_track: Resource
var race_offers: Array[Dictionary] = []
## Vom Spieler gewähltes nächstes Rennangebot (leer = noch nicht gewählt).
var player_chosen_race_offer: Dictionary = {}
## Aufseherdruck zum Zeitpunkt der Wettbestätigung (für Ergebnis-Delta).
var pressure_at_bet_time: int = 0
## Letztes abgeschlossenes Rennen war Boss (für Game-Over-Text).
var last_race_ended_as_boss: bool = false
## Zuletzt angewandter Run-Knoten (für erneutes present_from_state ohne Neu-Würfeln).
var last_branch_node: Dictionary = {}
## Sperrt Branch-Auflösung pro Rennen-Index (modulare UI / Refresh).
var branch_locked_for_race_index: int = -1
var active_track_mods: PackedStringArray = PackedStringArray()
var special_rule_flags: PackedStringArray = PackedStringArray()
var pressure_value: int = 0
var climate_streak_type: String = "mixed"
var climate_streak_remaining: int = 0
var resume_phase: String = ""
var active_race_seed: int = 0

var win_bet_target: int = -1
var win_bet_stake: int = 0
var place_bet_target: int = -1
var place_bet_stake: int = 0

var last_race_placements: Array[int] = []
var last_race_event_log: PackedStringArray = []
var last_pre_race_event_id: String = ""
var last_post_race_event_id: String = ""
var last_event_reason_lines: PackedStringArray = []

var cached_win_odds: float = 1.0
var cached_place_odds: float = 1.0
var last_win_prob: float = 0.2
var end_screen_won: bool = false
var end_screen_reason: String = ""
var last_telemetry_summary: String = ""
var last_checkpoint_leader: int = -1
var last_race_event_count: int = 0
var extra_bets: Dictionary = {}
var last_result_payload: Dictionary = {}
## Verbleibende Shop-Angebots-Neumischungen (Meta: Klemmbrett des Buchmachers).
var shop_offer_rerolls_remaining: int = 0
## Einmal pro Run: Notkladenzahlung wenn das Budget 0 ist (Pfütze vor dem nächsten Rennen).
var broke_stipend_used: bool = false

## Additive Modifikatoren (Runtime)
var moisture_fit_bonus: float = 0.0
var next_race_budget_bonus: int = 0
var mid_race_sprint_bonus: float = 0.0
var outsider_odds_bonus: float = 0.0
var extra_trait_slots: int = 0
var relic_fog_sprayer: bool = false
var relic_lucky_moss: bool = false
var relic_bookmaker_mistake: bool = false
var relic_cork_training: bool = false
var relic_moss_compass: bool = false

## Stall-Training für die aktuell gewählte Assel (run-lokal).
var player_training_speed: float = 0.0
var player_training_acceleration: float = 0.0
var player_training_stamina: float = 0.0
var player_training_cornering: float = 0.0

## Nachwirkungen aus Renn-Events (gelten ab dem nächsten Rennen).
var event_speed_mod: float = 0.0
var event_acceleration_mod: float = 0.0
var event_stamina_mod: float = 0.0
var event_cornering_mod: float = 0.0
var event_moisture_mod: float = 0.0

## Temporaere Effekte nur fuer das naechste/aktuelle Rennen.
var race_temp_player_speed_bonus: float = 0.0
var race_temp_player_cornering_bonus: float = 0.0
var race_temp_win_odds_mult: float = 1.0
var race_temp_place_odds_mult: float = 1.0
var race_temp_event_chance_delta: float = 0.0
var race_temp_reward_bonus: int = 0

var rng := RandomNumberGenerator.new()


func _ready() -> void:
	_load_resume_snapshot()


func start_new_run() -> void:
	rng.randomize()
	budget = START_BUDGET
	current_race_index = 0
	player_assel_index = 0
	selected_track = null
	race_offers.clear()
	player_chosen_race_offer.clear()
	last_branch_node.clear()
	branch_locked_for_race_index = -1
	pressure_at_bet_time = 0
	last_race_ended_as_boss = false
	active_track_mods.clear()
	special_rule_flags.clear()
	pressure_value = 0
	climate_streak_type = "mixed"
	climate_streak_remaining = 0
	last_checkpoint_leader = -1
	last_race_event_count = 0
	extra_bets.clear()
	last_result_payload.clear()
	_clear_bets()
	_reset_modifiers()
	_roll_new_climate_streak()
	_generate_race_offers()
	last_race_placements.clear()
	last_race_event_log.clear()
	last_event_reason_lines.clear()
	last_pre_race_event_id = ""
	last_post_race_event_id = ""
	last_telemetry_summary = ""
	broke_stipend_used = false
	resume_phase = ""
	active_race_seed = 0
	_apply_meta_start_modifiers()


func _reset_modifiers() -> void:
	moisture_fit_bonus = 0.0
	next_race_budget_bonus = 0
	mid_race_sprint_bonus = 0.0
	outsider_odds_bonus = 0.0
	extra_trait_slots = 0
	relic_fog_sprayer = false
	relic_lucky_moss = false
	relic_bookmaker_mistake = false
	relic_cork_training = false
	relic_moss_compass = false
	player_training_speed = 0.0
	player_training_acceleration = 0.0
	player_training_stamina = 0.0
	player_training_cornering = 0.0
	event_speed_mod = 0.0
	event_acceleration_mod = 0.0
	event_stamina_mod = 0.0
	event_cornering_mod = 0.0
	event_moisture_mod = 0.0
	reset_race_temporary_modifiers()


func _clear_bets() -> void:
	win_bet_target = -1
	win_bet_stake = 0
	place_bet_target = -1
	place_bet_stake = 0
	extra_bets.clear()


func reset_race_temporary_modifiers() -> void:
	race_temp_player_speed_bonus = 0.0
	race_temp_player_cornering_bonus = 0.0
	race_temp_win_odds_mult = 1.0
	race_temp_place_odds_mult = 1.0
	race_temp_event_chance_delta = 0.0
	race_temp_reward_bonus = 0


func apply_start_of_race_budget_bonus() -> void:
	if next_race_budget_bonus > 0:
		budget += next_race_budget_bonus
		next_race_budget_bonus = 0


func grant_broke_stipend_if_needed() -> int:
	if budget > 0:
		return 0
	if broke_stipend_used:
		return 0
	broke_stipend_used = true
	budget += BROKE_STIPEND_COINS
	return BROKE_STIPEND_COINS


func active_loadout_chip_labels() -> PackedStringArray:
	var out: PackedStringArray = []
	if relic_fog_sprayer:
		out.append(tr("RUN_CHIP_FOG"))
	if relic_lucky_moss:
		out.append(tr("RUN_CHIP_LUCKY_MOSS"))
	if relic_bookmaker_mistake:
		out.append(tr("RUN_CHIP_BOOK"))
	if relic_cork_training:
		out.append(tr("RUN_CHIP_CORK"))
	if relic_moss_compass:
		out.append(tr("RUN_CHIP_COMPASS"))
	if moisture_fit_bonus > 0.02:
		out.append(tr("RUN_CHIP_MOISTURE") % int(roundf(moisture_fit_bonus * 100.0)))
	if mid_race_sprint_bonus > 0.02:
		out.append(tr("RUN_CHIP_SPRINT"))
	if outsider_odds_bonus > 0.02:
		out.append(tr("RUN_CHIP_OUTSIDER"))
	if extra_trait_slots > 0:
		out.append(tr("RUN_CHIP_SLOTS") % extra_trait_slots)
	var train_sum := (
		player_training_speed
		+ player_training_acceleration
		+ player_training_stamina
		+ player_training_cornering
	)
	if train_sum > 0.05:
		out.append(tr("RUN_CHIP_STABLE"))
	var ev_tail := (
		absf(event_speed_mod)
		+ absf(event_acceleration_mod)
		+ absf(event_stamina_mod)
		+ absf(event_cornering_mod)
		+ absf(event_moisture_mod)
	)
	if ev_tail > 0.02:
		out.append(tr("RUN_CHIP_EVENT_TAIL"))
	return out


func active_loadout_bbcode() -> String:
	var chips := active_loadout_chip_labels()
	if chips.is_empty():
		return "[i]%s[/i]" % tr("RUN_LOADOUT_EMPTY")
	var parts: Array[String] = []
	for s in chips:
		parts.append("- %s" % s)
	return "\n".join(parts)


func apply_upgrade(u: Resource) -> void:
	if u == null:
		return
	var kind: int = int(u.get("effect_kind"))
	var val: float = float(u.get("effect_value"))
	match kind:
		0:
			moisture_fit_bonus += val
		1:
			next_race_budget_bonus += int(val)
		2:
			mid_race_sprint_bonus += val
		3:
			outsider_odds_bonus += val
		4:
			extra_trait_slots += int(val)
		5:
			relic_fog_sprayer = true
		6:
			relic_lucky_moss = true
		7:
			relic_bookmaker_mistake = true
		8:
			relic_cork_training = true
	var raw_upgrade_name: Variant = u.get("upgrade_name")
	var upgrade_key := "" if raw_upgrade_name == null else str(raw_upgrade_name)
	match upgrade_key:
		"RELIC_CONDENSATION_JAR_NAME":
			climate_streak_type = "wet"
			climate_streak_remaining = maxi(climate_streak_remaining, 2)
		"RELIC_ILLEGAL_HEAT_COIL_NAME":
			add_pressure(10)
		"RELIC_BAIT_FORCEPS_NAME":
			next_race_budget_bonus += 1
		"RELIC_TERRARIUM_MAP_NAME":
			extra_trait_slots += 1
		"RELIC_MOSS_COMPASS_NAME":
			relic_moss_compass = true
		_:
			pass


func advance_after_shop() -> void:
	current_race_index += 1
	branch_locked_for_race_index = -1
	last_branch_node.clear()
	selected_track = null
	active_race_seed = 0
	last_result_payload.clear()
	_clear_bets()
	climate_streak_remaining -= 1
	if climate_streak_remaining <= 0:
		_roll_new_climate_streak()
	_generate_race_offers()
	if current_race_index >= RACES_PER_RUN:
		run_ended.emit(true, tr("RUN_FINISHED_THREE_RACES"))
	else:
		apply_start_of_race_budget_bonus()


func has_resume_snapshot() -> bool:
	return not resume_phase.is_empty()


func clear_resume_snapshot() -> void:
	resume_phase = ""
	active_race_seed = 0
	last_result_payload.clear()
	if FileAccess.file_exists(ACTIVE_RUN_PATH):
		var err := DirAccess.remove_absolute(ProjectSettings.globalize_path(ACTIVE_RUN_PATH))
		if err != OK and err != ERR_DOES_NOT_EXIST:
			push_warning("RunState: Resume-Snapshot konnte nicht entfernt werden.")
	resume_snapshot_changed.emit(false)


func save_resume_snapshot(phase: String = "") -> void:
	if not phase.is_empty():
		resume_phase = phase
	if resume_phase.is_empty() or is_run_finished():
		clear_resume_snapshot()
		return
	var cfg := ConfigFile.new()
	cfg.set_value(ACTIVE_RUN_SECTION, ACTIVE_RUN_KEY_DATA, _build_resume_snapshot())
	if cfg.save(ACTIVE_RUN_PATH) != OK:
		push_warning("RunState: Resume-Snapshot konnte nicht gespeichert werden.")
		return
	resume_snapshot_changed.emit(true)


func restore_resume_snapshot() -> bool:
	return _load_resume_snapshot()


func _load_resume_snapshot() -> bool:
	var cfg := ConfigFile.new()
	if cfg.load(ACTIVE_RUN_PATH) != OK:
		resume_phase = ""
		resume_snapshot_changed.emit(false)
		return false
	var raw: Variant = cfg.get_value(ACTIVE_RUN_SECTION, ACTIVE_RUN_KEY_DATA, {})
	if typeof(raw) != TYPE_DICTIONARY:
		clear_resume_snapshot()
		return false
	if not _apply_resume_snapshot(raw as Dictionary):
		clear_resume_snapshot()
		return false
	resume_snapshot_changed.emit(true)
	return true


func _build_resume_snapshot() -> Dictionary:
	return {
		"version": ACTIVE_RUN_VERSION,
		"resume_phase": resume_phase,
		"rng_state": str(rng.state),
		"budget": budget,
		"current_race_index": current_race_index,
		"player_assel_index": player_assel_index,
		"selected_track": _serialize_track(selected_track as TrackData),
		"race_offers": race_offers.duplicate(true),
		"player_chosen_race_offer": player_chosen_race_offer.duplicate(true),
		"pressure_at_bet_time": pressure_at_bet_time,
		"last_race_ended_as_boss": last_race_ended_as_boss,
		"last_branch_node": last_branch_node.duplicate(true),
		"branch_locked_for_race_index": branch_locked_for_race_index,
		"active_track_mods": PackedStringArray(active_track_mods),
		"special_rule_flags": PackedStringArray(special_rule_flags),
		"pressure_value": pressure_value,
		"climate_streak_type": climate_streak_type,
		"climate_streak_remaining": climate_streak_remaining,
		"active_race_seed": active_race_seed,
		"win_bet_target": win_bet_target,
		"win_bet_stake": win_bet_stake,
		"place_bet_target": place_bet_target,
		"place_bet_stake": place_bet_stake,
		"last_race_placements": last_race_placements.duplicate(true),
		"last_race_event_log": PackedStringArray(last_race_event_log),
		"last_pre_race_event_id": last_pre_race_event_id,
		"last_post_race_event_id": last_post_race_event_id,
		"last_event_reason_lines": PackedStringArray(last_event_reason_lines),
		"cached_win_odds": cached_win_odds,
		"cached_place_odds": cached_place_odds,
		"last_win_prob": last_win_prob,
		"end_screen_won": end_screen_won,
		"end_screen_reason": end_screen_reason,
		"last_telemetry_summary": last_telemetry_summary,
		"last_checkpoint_leader": last_checkpoint_leader,
		"last_race_event_count": last_race_event_count,
		"extra_bets": extra_bets.duplicate(true),
		"last_result_payload": last_result_payload.duplicate(true),
		"shop_offer_rerolls_remaining": shop_offer_rerolls_remaining,
		"broke_stipend_used": broke_stipend_used,
		"moisture_fit_bonus": moisture_fit_bonus,
		"next_race_budget_bonus": next_race_budget_bonus,
		"mid_race_sprint_bonus": mid_race_sprint_bonus,
		"outsider_odds_bonus": outsider_odds_bonus,
		"extra_trait_slots": extra_trait_slots,
		"relic_fog_sprayer": relic_fog_sprayer,
		"relic_lucky_moss": relic_lucky_moss,
		"relic_bookmaker_mistake": relic_bookmaker_mistake,
		"relic_cork_training": relic_cork_training,
		"relic_moss_compass": relic_moss_compass,
		"player_training_speed": player_training_speed,
		"player_training_acceleration": player_training_acceleration,
		"player_training_stamina": player_training_stamina,
		"player_training_cornering": player_training_cornering,
		"event_speed_mod": event_speed_mod,
		"event_acceleration_mod": event_acceleration_mod,
		"event_stamina_mod": event_stamina_mod,
		"event_cornering_mod": event_cornering_mod,
		"event_moisture_mod": event_moisture_mod,
		"race_temp_player_speed_bonus": race_temp_player_speed_bonus,
		"race_temp_player_cornering_bonus": race_temp_player_cornering_bonus,
		"race_temp_win_odds_mult": race_temp_win_odds_mult,
		"race_temp_place_odds_mult": race_temp_place_odds_mult,
		"race_temp_event_chance_delta": race_temp_event_chance_delta,
		"race_temp_reward_bonus": race_temp_reward_bonus,
	}


func _apply_resume_snapshot(raw: Dictionary) -> bool:
	if int(raw.get("version", -1)) != ACTIVE_RUN_VERSION:
		return false
	var phase := str(raw.get("resume_phase", "")).strip_edges()
	if phase.is_empty():
		return false
	resume_phase = phase
	var rng_state_raw := str(raw.get("rng_state", "0"))
	if rng_state_raw.is_valid_int():
		rng.state = int(rng_state_raw)
	budget = maxi(0, int(raw.get("budget", START_BUDGET)))
	current_race_index = maxi(0, int(raw.get("current_race_index", 0)))
	player_assel_index = maxi(0, int(raw.get("player_assel_index", 0)))
	selected_track = _deserialize_track(raw.get("selected_track", {}))
	race_offers = _duplicate_dict_array(raw.get("race_offers", []))
	player_chosen_race_offer = _dict_or_empty(raw.get("player_chosen_race_offer", {}))
	pressure_at_bet_time = int(raw.get("pressure_at_bet_time", 0))
	last_race_ended_as_boss = bool(raw.get("last_race_ended_as_boss", false))
	last_branch_node = _dict_or_empty(raw.get("last_branch_node", {}))
	branch_locked_for_race_index = int(raw.get("branch_locked_for_race_index", -1))
	active_track_mods = _packed_string_array(raw.get("active_track_mods", []))
	special_rule_flags = _packed_string_array(raw.get("special_rule_flags", []))
	pressure_value = clampi(int(raw.get("pressure_value", 0)), 0, PRESSURE_MAX)
	climate_streak_type = str(raw.get("climate_streak_type", "mixed"))
	climate_streak_remaining = maxi(0, int(raw.get("climate_streak_remaining", 0)))
	active_race_seed = int(raw.get("active_race_seed", 0))
	win_bet_target = int(raw.get("win_bet_target", -1))
	win_bet_stake = maxi(0, int(raw.get("win_bet_stake", 0)))
	place_bet_target = int(raw.get("place_bet_target", -1))
	place_bet_stake = maxi(0, int(raw.get("place_bet_stake", 0)))
	last_race_placements = _packed_int_array(raw.get("last_race_placements", []))
	last_race_event_log = _packed_string_array(raw.get("last_race_event_log", []))
	last_pre_race_event_id = str(raw.get("last_pre_race_event_id", ""))
	last_post_race_event_id = str(raw.get("last_post_race_event_id", ""))
	last_event_reason_lines = _packed_string_array(raw.get("last_event_reason_lines", []))
	cached_win_odds = float(raw.get("cached_win_odds", 1.0))
	cached_place_odds = float(raw.get("cached_place_odds", 1.0))
	last_win_prob = float(raw.get("last_win_prob", 0.2))
	end_screen_won = bool(raw.get("end_screen_won", false))
	end_screen_reason = str(raw.get("end_screen_reason", ""))
	last_telemetry_summary = str(raw.get("last_telemetry_summary", ""))
	last_checkpoint_leader = int(raw.get("last_checkpoint_leader", -1))
	last_race_event_count = maxi(0, int(raw.get("last_race_event_count", 0)))
	extra_bets = _dict_or_empty(raw.get("extra_bets", {}))
	last_result_payload = _dict_or_empty(raw.get("last_result_payload", {}))
	shop_offer_rerolls_remaining = maxi(0, int(raw.get("shop_offer_rerolls_remaining", 0)))
	broke_stipend_used = bool(raw.get("broke_stipend_used", false))
	moisture_fit_bonus = float(raw.get("moisture_fit_bonus", 0.0))
	next_race_budget_bonus = int(raw.get("next_race_budget_bonus", 0))
	mid_race_sprint_bonus = float(raw.get("mid_race_sprint_bonus", 0.0))
	outsider_odds_bonus = float(raw.get("outsider_odds_bonus", 0.0))
	extra_trait_slots = int(raw.get("extra_trait_slots", 0))
	relic_fog_sprayer = bool(raw.get("relic_fog_sprayer", false))
	relic_lucky_moss = bool(raw.get("relic_lucky_moss", false))
	relic_bookmaker_mistake = bool(raw.get("relic_bookmaker_mistake", false))
	relic_cork_training = bool(raw.get("relic_cork_training", false))
	relic_moss_compass = bool(raw.get("relic_moss_compass", false))
	player_training_speed = float(raw.get("player_training_speed", 0.0))
	player_training_acceleration = float(raw.get("player_training_acceleration", 0.0))
	player_training_stamina = float(raw.get("player_training_stamina", 0.0))
	player_training_cornering = float(raw.get("player_training_cornering", 0.0))
	event_speed_mod = float(raw.get("event_speed_mod", 0.0))
	event_acceleration_mod = float(raw.get("event_acceleration_mod", 0.0))
	event_stamina_mod = float(raw.get("event_stamina_mod", 0.0))
	event_cornering_mod = float(raw.get("event_cornering_mod", 0.0))
	event_moisture_mod = float(raw.get("event_moisture_mod", 0.0))
	race_temp_player_speed_bonus = float(raw.get("race_temp_player_speed_bonus", 0.0))
	race_temp_player_cornering_bonus = float(raw.get("race_temp_player_cornering_bonus", 0.0))
	race_temp_win_odds_mult = float(raw.get("race_temp_win_odds_mult", 1.0))
	race_temp_place_odds_mult = float(raw.get("race_temp_place_odds_mult", 1.0))
	race_temp_event_chance_delta = float(raw.get("race_temp_event_chance_delta", 0.0))
	race_temp_reward_bonus = int(raw.get("race_temp_reward_bonus", 0))
	return true


func _serialize_track(track: TrackData) -> Dictionary:
	if track == null:
		return {}
	return {
		"resource_path": track.resource_path,
		"track_name": track.track_name,
		"length": track.length,
		"surface_type": int(track.surface_type),
		"humidity": track.humidity,
		"temperature": track.temperature,
		"turn_count": track.turn_count,
		"hazards": track.hazards,
		"event_chance": track.event_chance,
		"visual_theme": track.visual_theme,
		"is_boss_track": track.is_boss_track,
		"description": track.description,
	}


func _deserialize_track(raw: Variant) -> TrackData:
	if typeof(raw) != TYPE_DICTIONARY:
		return null
	var data := raw as Dictionary
	var base: TrackData = null
	var path := str(data.get("resource_path", ""))
	if not path.is_empty() and ResourceLoader.exists(path):
		var loaded: Resource = load(path)
		if loaded is TrackData:
			base = (loaded as TrackData).duplicate(true)
	if base == null:
		base = TrackData.new()
	base.track_name = str(data.get("track_name", base.track_name))
	base.length = float(data.get("length", base.length))
	base.surface_type = int(data.get("surface_type", base.surface_type))
	base.humidity = float(data.get("humidity", base.humidity))
	base.temperature = float(data.get("temperature", base.temperature))
	base.turn_count = int(data.get("turn_count", base.turn_count))
	base.hazards = int(data.get("hazards", base.hazards))
	base.event_chance = float(data.get("event_chance", base.event_chance))
	base.visual_theme = str(data.get("visual_theme", base.visual_theme))
	base.is_boss_track = bool(data.get("is_boss_track", base.is_boss_track))
	base.description = str(data.get("description", base.description))
	return base


func _dict_or_empty(raw: Variant) -> Dictionary:
	return raw.duplicate(true) if typeof(raw) == TYPE_DICTIONARY else {}


func _duplicate_dict_array(raw: Variant) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	if typeof(raw) != TYPE_ARRAY:
		return out
	for item in raw as Array:
		if typeof(item) == TYPE_DICTIONARY:
			out.append((item as Dictionary).duplicate(true))
	return out


func _packed_string_array(raw: Variant) -> PackedStringArray:
	var out := PackedStringArray()
	if typeof(raw) != TYPE_ARRAY and typeof(raw) != TYPE_PACKED_STRING_ARRAY:
		return out
	for item in raw:
		out.append(str(item))
	return out


func _packed_int_array(raw: Variant) -> Array[int]:
	var out: Array[int] = []
	if typeof(raw) != TYPE_ARRAY:
		return out
	for item in raw as Array:
		out.append(int(item))
	return out


func is_run_finished() -> bool:
	return current_race_index >= RACES_PER_RUN


func race_variance_scale() -> float:
	var pressure_bonus := float(pressure_level()) * 0.06
	match current_race_index:
		0:
			return 0.85 + pressure_bonus
		1:
			return 1.0 + pressure_bonus
		_:
			return 1.2 + pressure_bonus


func apply_stable_choice(choice_id: String) -> void:
	match choice_id:
		"sprint":
			player_training_acceleration += 0.7
			player_training_speed += 0.35
		"corners":
			player_training_cornering += 0.8
		"stamina":
			player_training_stamina += 0.9
		_:
			pass


func player_training_summary() -> String:
	return tr("RUN_TRAINING_SUMMARY") % [
		player_training_speed,
		player_training_acceleration,
		player_training_stamina,
		player_training_cornering
	]


func apply_race_aftereffects(event_kinds: PackedStringArray) -> void:
	var heat_hits := 0
	var gravel_hits := 0
	var food_hits := 0
	var pack_hits := 0
	var drop_hits := 0
	for ev in event_kinds:
		match ev:
			"heat":
				heat_hits += 1
			"gravel":
				gravel_hits += 1
			"food":
				food_hits += 1
			"pack":
				pack_hits += 1
			"drop":
				drop_hits += 1
			_:
				pass

	event_speed_mod += float(food_hits) * 0.08
	event_stamina_mod += float(food_hits) * 0.12
	event_acceleration_mod += float(pack_hits) * 0.08
	event_cornering_mod -= float(gravel_hits) * 0.1
	event_speed_mod -= float(heat_hits) * 0.08
	event_moisture_mod += float(drop_hits) * 0.04
	event_moisture_mod -= float(heat_hits) * 0.03

	event_speed_mod = clampf(event_speed_mod, -0.5, 0.8)
	event_acceleration_mod = clampf(event_acceleration_mod, -0.4, 0.7)
	event_stamina_mod = clampf(event_stamina_mod, -0.4, 0.9)
	event_cornering_mod = clampf(event_cornering_mod, -0.8, 0.6)
	event_moisture_mod = clampf(event_moisture_mod, -0.25, 0.3)


func aftereffect_summary() -> String:
	return tr("RUN_AFTEREFFECT_SUMMARY") % [
		event_speed_mod,
		event_acceleration_mod,
		event_stamina_mod,
		event_cornering_mod,
		event_moisture_mod
	]


func pressure_level() -> int:
	if pressure_value >= 80:
		return 3
	if pressure_value >= 55:
		return 2
	if pressure_value >= 30:
		return 1
	return 0


func add_pressure(amount: int) -> void:
	pressure_value = clampi(pressure_value + amount, 0, PRESSURE_MAX)


func reduce_pressure(amount: int) -> void:
	pressure_value = clampi(pressure_value - amount, 0, PRESSURE_MAX)


func set_player_chosen_race_offer(offer: Dictionary) -> void:
	player_chosen_race_offer = offer.duplicate(true)


func clear_player_chosen_race_offer() -> void:
	player_chosen_race_offer.clear()


func set_active_track_context(mods: PackedStringArray, rules: PackedStringArray) -> void:
	active_track_mods = mods
	special_rule_flags = rules


func _roll_new_climate_streak() -> void:
	var roll := rng.randf()
	if roll < 0.4:
		climate_streak_type = "wet"
	elif roll < 0.8:
		climate_streak_type = "dry"
	else:
		climate_streak_type = "mixed"
	climate_streak_remaining = 3


func ensure_race_offers_for_next_race() -> void:
	if race_offers.is_empty():
		_generate_race_offers()


func _generate_race_offers() -> void:
	race_offers.clear()
	if current_race_index >= RACES_PER_RUN:
		return
	var target_count: int = 3 + (rng.randi() % 2)
	var risk_profiles: PackedStringArray = ["safe", "balanced", "risky"]
	var seen: Dictionary = {}
	var guard: int = 0
	var max_attempts: int = target_count * 14
	while race_offers.size() < target_count and guard < max_attempts:
		guard += 1
		var i := race_offers.size()
		var risk: String = risk_profiles[i % risk_profiles.size()]
		if i >= risk_profiles.size():
			risk = risk_profiles[rng.randi_range(0, risk_profiles.size() - 1)]
		var node_type := "race"
		if current_race_index == RACES_PER_RUN - 1 and risk == "risky":
			node_type = "boss"
		elif risk == "risky" and rng.randf() < 0.45:
			node_type = "elite"
		elif risk == "balanced" and rng.randf() < 0.35:
			node_type = "event"
		var offer := {
			"id": "race_%d_%d_%s_%d" % [current_race_index, i, risk, guard],
			"type": node_type,
			"risk": risk,
			"reward_hint": _node_reward_hint(risk),
			"seed": rng.randi(),
		}
		offer["track_path"] = RunBranchResolver.candidate_track_path_for_offer(offer, self)
		var fp := "%s|%s|%s" % [str(offer.get("track_path", "")), risk, node_type]
		if seen.has(fp):
			continue
		seen[fp] = true
		race_offers.append(offer)


func _node_reward_hint(risk: String) -> String:
	match risk:
		"safe":
			return tr("UI_NODE_REWARD_SAFE")
		"balanced":
			return tr("UI_NODE_REWARD_BALANCED")
		_:
			return tr("UI_NODE_REWARD_RISKY")


func _apply_meta_start_modifiers() -> void:
	if not is_inside_tree():
		return
	var gs: Node = get_node_or_null("/root/GameState")
	if gs == null:
		return
	shop_offer_rerolls_remaining = 1 if bool(gs.call("has_meta_unlock", "unlock.relic_ledger_clip")) else 0
	if bool(gs.call("has_meta_unlock", "unlock.archetype_digger")):
		player_training_cornering += 0.35
		event_cornering_mod += 0.03
	if bool(gs.call("has_meta_unlock", "unlock.archetype_sprinter")):
		player_training_speed += 0.45
		add_pressure(6)
	if bool(gs.call("has_meta_unlock", "unlock.bet_exacta_duo")):
		outsider_odds_bonus += 0.03
	if bool(gs.call("has_meta_unlock", "unlock.bet_split_swing")):
		mid_race_sprint_bonus += 0.05
	var challenges: Variant = gs.call("get_active_challenge_ids")
	for ch in challenges:
		match str(ch):
			"unlock.challenge_rain_clock":
				climate_streak_type = "wet"
				climate_streak_remaining = maxi(climate_streak_remaining, 5)
			"unlock.challenge_debt_spiral":
				budget = maxi(0, budget - 4)
			"unlock.challenge_noisy_crowd":
				add_pressure(10)
			_:
				pass
