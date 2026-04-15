extends Node
class_name RaceSimulator

signal announcement(text: String)
signal event_kind_emitted(kind: String)
signal positions_updated(progresses: PackedFloat32Array, names: PackedStringArray)
signal race_finished(placements: Array[int])
signal special_phase_changed(phase_idx: int, phase_total: int)
## Makro-Rennphasen: Armed → Countdown (UI 3-2-1) → Racing → Finished.
signal race_phase_changed(phase: int)

const PHASE_ARMED := 0
const PHASE_COUNTDOWN := 1
const PHASE_RACING := 2
const PHASE_FINISHED := 3

const FINISH_LINE := 1.0
const TICK_SEC := 0.085
## Soll-Dauer für normierten Verlauf 0→1 (Zuschauer-Tempo); Strecke + Feld-Speed skalieren leicht.
const RACE_DURATION_SEC_MIN := 10.0
const RACE_DURATION_SEC_MAX := 20.0
const TRACK_LENGTH_SHORT := 80.0
const TRACK_LENGTH_LONG := 120.0
const REF_MEAN_FIELD_SPEED := 1.0
const RUN_EVENT_SYSTEM := preload("res://scripts/managers/run_event_system.gd")

var _rng := RandomNumberGenerator.new()
var _assels: Array[AsselData] = []
var _assel_names: PackedStringArray = PackedStringArray()
var _track: TrackData
var _run: RunState
var _player_index: int = 0

var _progress: PackedFloat32Array = PackedFloat32Array()
var _speed: PackedFloat32Array = PackedFloat32Array()
var _stamina: PackedFloat32Array = PackedFloat32Array()
var _temp_boost: PackedFloat32Array = PackedFloat32Array()
var _temp_boost_ticks: PackedInt32Array = PackedInt32Array()
var _hazard_shield: PackedFloat32Array = PackedFloat32Array()

var _tick: int = 0
var _finished: bool = false
var _timer: Timer
var _last_event_kind: String = ""
var _checkpoint_leader_idx: int = -1
var _mid_event_trigger_count: int = 0
var _event_cooldown_ticks_remaining: int = 0
var _boss_phase_idx: int = 0
var _target_race_seconds: float = 15.0
var _race_phase: int = PHASE_ARMED


func _ready() -> void:
	_ensure_timer()


func _ensure_timer() -> void:
	if _timer != null:
		return
	_timer = Timer.new()
	_timer.wait_time = TICK_SEC
	_timer.timeout.connect(_on_tick)
	add_child(_timer)


func setup(assels: Array[AsselData], track: TrackData, run_state: RunState, player_idx: int, race_seed: int = 0) -> void:
	_ensure_timer()
	if race_seed != 0:
		_rng.seed = race_seed
	else:
		_rng.randomize()
	_assels = assels.duplicate()
	_assel_names = PackedStringArray()
	for a in _assels:
		_assel_names.append(a.localized_name())
	_track = track if track != null else TrackData.new()
	_run = run_state
	_player_index = player_idx
	_finished = false
	_tick = 0
	_last_event_kind = ""
	_checkpoint_leader_idx = -1
	_mid_event_trigger_count = 0
	_event_cooldown_ticks_remaining = 0
	_boss_phase_idx = 0
	_progress.resize(_assels.size())
	_speed.resize(_assels.size())
	_stamina.resize(_assels.size())
	_temp_boost.resize(_assels.size())
	_temp_boost_ticks.resize(_assels.size())
	_hazard_shield.resize(_assels.size())
	for i in _assels.size():
		_progress[i] = 0.0
		_stamina[i] = _assels[i].stamina
		_temp_boost[i] = 0.0
		_temp_boost_ticks[i] = 0
		_hazard_shield[i] = 0.0
		_recalc_speed(i)
	_target_race_seconds = _compute_target_race_seconds()
	_race_phase = PHASE_ARMED
	race_phase_changed.emit(PHASE_ARMED)


func current_race_phase() -> int:
	return _race_phase


func _set_race_phase(next: int) -> void:
	if _race_phase == next:
		return
	_race_phase = next
	race_phase_changed.emit(_race_phase)


func enter_countdown_phase() -> void:
	if _finished:
		return
	_set_race_phase(PHASE_COUNTDOWN)


func _compute_target_race_seconds() -> float:
	if _track == null or _assels.is_empty():
		return 15.0
	var mean_spd := 0.0
	for i in _assels.size():
		mean_spd += _speed[i]
	mean_spd /= float(_assels.size())
	var len_clamped := clampf(_track.length, 70.0, 130.0)
	var by_track := lerpf(
		RACE_DURATION_SEC_MIN,
		RACE_DURATION_SEC_MAX,
		inverse_lerp(TRACK_LENGTH_SHORT, TRACK_LENGTH_LONG, len_clamped)
	)
	var by_assels := by_track * (REF_MEAN_FIELD_SPEED / maxf(0.18, mean_spd))
	return clampf(by_assels, RACE_DURATION_SEC_MIN, RACE_DURATION_SEC_MAX)


func start_race() -> void:
	_ensure_timer()
	_finished = false
	_set_race_phase(PHASE_RACING)
	if _run.special_rule_flags.has("rule_boss_phases"):
		_set_boss_phase(1)
	_timer.start()


func stop_race() -> void:
	if _timer != null:
		_timer.stop()


func _on_tick() -> void:
	if _finished or _track == null:
		return
	_tick += 1
	if _event_cooldown_ticks_remaining > 0:
		_event_cooldown_ticks_remaining -= 1
	var variance := _run.race_variance_scale()
	var effective_event_chance := clampf(_track.event_chance + _run.race_temp_event_chance_delta, 0.02, 0.7)
	if _run.special_rule_flags.has("rule_elite_risk"):
		effective_event_chance = clampf(effective_event_chance + 0.08, 0.02, 0.82)
	if _run.special_rule_flags.has("rule_blackout"):
		effective_event_chance = clampf(effective_event_chance + 0.03, 0.02, 0.82)
	if _run.special_rule_flags.has("rule_boss_phases"):
		match _boss_phase_idx:
			1:
				effective_event_chance = clampf(effective_event_chance - 0.02, 0.02, 0.82)
			2:
				effective_event_chance = clampf(effective_event_chance + 0.12, 0.02, 0.85)
			3:
				effective_event_chance = clampf(effective_event_chance + 0.08, 0.02, 0.85)
	if _event_cooldown_ticks_remaining <= 0 and _rng.randf() < effective_event_chance * variance:
		_trigger_random_event()
	for i in _assels.size():
		if _temp_boost_ticks[i] > 0:
			_temp_boost_ticks[i] -= 1
			if _temp_boost_ticks[i] <= 0:
				_temp_boost[i] = 0.0
		_apply_pack_bonus(i)
		if _run.mid_race_sprint_bonus > 0.0 and i == _player_index and _progress[i] >= 0.5:
			_speed[i] += _run.mid_race_sprint_bonus * 0.02
		_apply_track_modifiers(i)
		_apply_boss_phase_tick(i)
		var step: float = _speed[i] * TICK_SEC / _target_race_seconds
		_progress[i] += step * _rng.randf_range(0.92, 1.08) * variance
		_stamina[i] = maxf(0.2, _stamina[i] - TICK_SEC * 0.08 * _assels[i].weight)
		_recalc_speed(i)
	positions_updated.emit(_progress.duplicate(), _assel_names)
	var leader := 0.0
	for p in _progress:
		leader = maxf(leader, p)
	_update_boss_phase_by_progress(leader)
	if _checkpoint_leader_idx < 0 and leader >= 0.5:
		_checkpoint_leader_idx = _find_leader_idx()
	if leader >= FINISH_LINE:
		_finish_placements()


func _finish_placements() -> void:
	_finished = true
	if _timer != null:
		_timer.stop()
	_set_race_phase(PHASE_FINISHED)
	var order: Array[int] = []
	var idxs: Array[int] = []
	for i in _assels.size():
		idxs.append(i)
	idxs.sort_custom(func(a, b): return _progress[a] > _progress[b])
	for i in idxs:
		order.append(i)
	race_finished.emit(order)


func _recalc_speed(i: int) -> void:
	var a := _assels[i]
	var t := _track
	var base_speed := a.base_speed
	var acceleration := a.acceleration
	var stamina := _stamina[i]
	var cornering := a.cornering
	var moisture_fit_bonus := _run.moisture_fit_bonus
	if i == _player_index:
		base_speed += _run.player_training_speed
		acceleration += _run.player_training_acceleration
		stamina += _run.player_training_stamina * 0.15
		cornering += _run.player_training_cornering
		base_speed += _run.race_temp_player_speed_bonus
		cornering += _run.race_temp_player_cornering_bonus
		base_speed += _run.event_speed_mod
		acceleration += _run.event_acceleration_mod
		stamina += _run.event_stamina_mod * 0.15
		cornering += _run.event_cornering_mod
		moisture_fit_bonus += _run.event_moisture_mod
	var spd: float = base_speed * 0.12 + acceleration * 0.06
	var hum := t.humidity
	spd += (a.moisture_affinity + moisture_fit_bonus - hum) * 0.08
	match t.surface_type:
		TrackData.SurfaceType.MOSS:
			spd += a.surface_affinity_moss * 0.07
		TrackData.SurfaceType.BARK:
			spd += a.surface_affinity_bark * 0.07
			if _run.relic_cork_training:
				spd += 0.04
		TrackData.SurfaceType.GRAVEL:
			spd += a.surface_affinity_gravel * 0.07
		TrackData.SurfaceType.CARDBOARD:
			spd += (cornering * 0.02 + acceleration * 0.02)
		_:
			spd += (a.surface_affinity_moss + a.surface_affinity_bark) * 0.03
	if t.temperature > 0.58:
		spd -= (1.0 - a.moisture_affinity) * 0.05
	for trait_data in a.traits:
		if trait_data == null:
			continue
		if trait_data.trait_key == "lampenpanik" and t.temperature > 0.55:
			spd += trait_data.heat_penalty_mult
		if trait_data.trait_key == "feuchtefresser":
			spd += 0.055 if t.humidity >= 0.58 else -0.04
		if trait_data.trait_key == "staubsprinter" and _progress[i] < 0.25 and t.humidity < 0.45:
			spd += 0.06
		if trait_data.trait_key == "nachzuegler_turbo" and _progress[i] > 0.66:
			spd += 0.065
		if trait_data.trait_key == "torbrecher" and _progress[i] > 0.48 and _progress[i] < 0.62:
			spd += 0.05
		if trait_data.trait_key == "tunnelblick" and t.surface_type == TrackData.SurfaceType.CARDBOARD:
			spd += trait_data.narrow_track_bonus * 0.06
			if _run.relic_cork_training:
				spd += 0.018
		else:
			spd += trait_data.moss_affinity_bonus * 0.02 if t.surface_type == TrackData.SurfaceType.MOSS else 0.0
			spd += trait_data.bark_affinity_bonus * 0.02 if t.surface_type == TrackData.SurfaceType.BARK else 0.0
			spd += trait_data.gravel_affinity_bonus * 0.02 if t.surface_type == TrackData.SurfaceType.GRAVEL else 0.0
	if _run.relic_fog_sprayer and _trait_by_key(a, "mooslaeufer"):
		spd += t.humidity * 0.02
	spd *= 0.65 + stamina * 0.07
	spd += _temp_boost[i]
	spd += _hazard_shield[i] * 0.01
	_speed[i] = maxf(0.04, spd)


func _apply_pack_proximity_bonus(i: int) -> void:
	var pulk_trait := _trait_by_key(_assels[i], "pulkgeist")
	if pulk_trait == null:
		return
	var close := 0
	for j in _assels.size():
		if j == i:
			continue
		if absf(_progress[i] - _progress[j]) < 0.06:
			close += 1
	if close > 0:
		_speed[i] += pulk_trait.pack_proximity_bonus * 0.03 * float(close)


func _trait_by_key(a: AsselData, key: String) -> TraitData:
	for t in a.traits:
		if t and t.trait_key == key:
			return t
	return null


func _apply_pack_bonus(i: int) -> void:
	_recalc_speed(i)
	_apply_pack_proximity_bonus(i)


func _trigger_random_event() -> void:
	_mid_event_trigger_count += 1
	_event_cooldown_ticks_remaining = _event_cooldown_ticks()
	var event_kind := _pick_event_kind()
	_last_event_kind = event_kind
	event_kind_emitted.emit(event_kind)
	match event_kind:
		"drop":
			announcement.emit(tr("EVENT_ANNOUNCE_DROP"))
			for i in _assels.size():
				if _assels[i].moisture_affinity > 0.55 or _trait_by_key(_assels[i], "mooslaeufer"):
					_temp_boost[i] += 0.06
					_temp_boost_ticks[i] = 8
		"heat":
			announcement.emit(tr("EVENT_ANNOUNCE_HEAT"))
			for i in _assels.size():
				var malus := (1.0 - _assels[i].moisture_affinity) * 0.04
				if _trait_by_key(_assels[i], "lampenpanik"):
					malus *= 1.6
				_temp_boost[i] -= malus
				_temp_boost_ticks[i] = maxi(_temp_boost_ticks[i], 10)
		"gravel":
			announcement.emit(tr("EVENT_ANNOUNCE_GRAVEL"))
			for i in _assels.size():
				var resist := 0.0
				for trait_data in _assels[i].traits:
					if trait_data:
						resist += trait_data.hazard_resist
				if _trait_by_key(_assels[i], "einroller"):
					resist += 0.5
				if resist < 0.35:
					_temp_boost[i] -= 0.03 * (1.0 - resist)
					_temp_boost_ticks[i] = maxi(_temp_boost_ticks[i], 6)
				else:
					_hazard_shield[i] = minf(1.0, _hazard_shield[i] + 0.2)
		"food":
			announcement.emit(tr("EVENT_ANNOUNCE_FOOD"))
			for i in _assels.size():
				var rest_trait := _trait_by_key(_assels[i], "restefresser")
				if rest_trait:
					_temp_boost[i] += 0.05 + rest_trait.food_event_bonus * 0.02
					_temp_boost_ticks[i] = maxi(_temp_boost_ticks[i], 7)
				else:
					_temp_boost[i] -= 0.015
					_temp_boost_ticks[i] = maxi(_temp_boost_ticks[i], 5)
		"pack":
			announcement.emit(tr("EVENT_ANNOUNCE_PACK"))
			var avg := 0.0
			for p in _progress:
				avg += p
			avg /= float(max(1, _progress.size()))
			for i in _assels.size():
				if absf(_progress[i] - avg) < 0.04:
					var pack_trait := _trait_by_key(_assels[i], "pulkgeist")
					if pack_trait:
						_temp_boost[i] += 0.04
					else:
						_temp_boost[i] -= 0.01
					_temp_boost_ticks[i] = maxi(_temp_boost_ticks[i], 5)
		"draft":
			announcement.emit(tr("EVENT_ANNOUNCE_DRAFT"))
			for i in _assels.size():
				var bonus := 0.012
				if _trait_by_key(_assels[i], "pulkgeist"):
					bonus += 0.018
				_temp_boost[i] += bonus
				_temp_boost_ticks[i] = maxi(_temp_boost_ticks[i], 6)


func _event_cooldown_ticks() -> int:
	# Etwas großzügigerer Mindestabstand zwischen Mid-Race-Events (ruhigeres Tempo, vergleichbar Web-Drossel-Idee).
	return clampi(int(round(1.2 / TICK_SEC)), 12, 18)


func _pick_event_kind() -> String:
	var unlocked_events := PackedStringArray(["pre_basic", "post_basic"])
	var loop := Engine.get_main_loop()
	if loop is SceneTree:
		var tree := loop as SceneTree
		if tree.root.has_node("GameState"):
			var gs := tree.root.get_node("GameState")
			if gs != null and gs.has_method("unlocked_event_keys"):
				unlocked_events = gs.unlocked_event_keys()
	return RUN_EVENT_SYSTEM.pick_mid_race_event_kind(
		_track,
		_assels.size(),
		_last_event_kind,
		_rng,
		unlocked_events
	)


func _apply_track_modifiers(i: int) -> void:
	for mod_id in _run.active_track_mods:
		match mod_id:
			"trackmod.wet_pockets":
				if _rng.randf() < 0.06:
					_temp_boost[i] += 0.025 if _assels[i].moisture_affinity >= 0.5 else -0.018
			"trackmod.dust_lanes":
				if _rng.randf() < 0.05:
					_temp_boost[i] += 0.03 if _assels[i].moisture_affinity < 0.5 else -0.012
			"trackmod.lamp_hotspots":
				if _rng.randf() < 0.05:
					var malus := 0.022 * (1.0 - _assels[i].moisture_affinity)
					_temp_boost[i] -= malus
			"trackmod.bait_checkpoints":
				if _progress[i] > 0.45 and _progress[i] < 0.55 and _rng.randf() < 0.08:
					_temp_boost[i] += 0.028
			"trackmod.toy_tunnels":
				if _rng.randf() < 0.04:
					_temp_boost[i] += 0.018 if _assels[i].cornering >= 5.0 else -0.018
			_:
				pass


func _apply_boss_phase_tick(i: int) -> void:
	if not _run.special_rule_flags.has("rule_boss_phases"):
		return
	match _boss_phase_idx:
		1:
			if _assels[i].moisture_affinity >= 0.55:
				_temp_boost[i] += 0.004
		2:
			if _rng.randf() < 0.05:
				_temp_boost[i] += 0.018 if _assels[i].cornering >= 5.0 else -0.012
		3:
			if _progress[i] > 0.7:
				_temp_boost[i] += 0.02 if _stamina[i] >= 4.0 else -0.015
				if i == _player_index:
					_temp_boost[i] += 0.01
		_:
			pass


func _update_boss_phase_by_progress(leader_progress: float) -> void:
	if not _run.special_rule_flags.has("rule_boss_phases"):
		return
	if leader_progress >= 0.67:
		_set_boss_phase(3)
	elif leader_progress >= 0.34:
		_set_boss_phase(2)
	else:
		_set_boss_phase(1)


func _set_boss_phase(phase_idx: int) -> void:
	if _boss_phase_idx == phase_idx:
		return
	_boss_phase_idx = phase_idx
	special_phase_changed.emit(_boss_phase_idx, 3)
	announcement.emit(tr("UI_SPECIAL_RULE_PHASE") % [_boss_phase_idx, 3])


func _find_leader_idx() -> int:
	var best_idx := 0
	var best_progress := -1.0
	for i in _progress.size():
		if _progress[i] > best_progress:
			best_progress = _progress[i]
			best_idx = i
	return best_idx


func checkpoint_leader_idx() -> int:
	return _checkpoint_leader_idx


func mid_event_trigger_count() -> int:
	return _mid_event_trigger_count
