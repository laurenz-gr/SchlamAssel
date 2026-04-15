extends Control
## Zentraler Phasen-Controller: PRE_RACE → BETTING → RACING → RESULT → SHOP → nächstes Rennen.

enum Phase { NODE_SELECT, PRE_RACE, BETTING, RACING, RESULT, STABLE, SHOP }

const ASSEL_PATHS: Array[String] = [
	"res://data/assels/moosblitz.tres",
	"res://data/assels/kork_karl.tres",
	"res://data/assels/kies_kaethe.tres",
	"res://data/assels/kugelmax.tres",
	"res://data/assels/schwarm_susi.tres",
	"res://data/assels/troepfel_toni.tres",
]

const TRAIT_VARIANT_PATHS: Array[String] = [
	"res://data/traits/feuchtefresser.tres",
	"res://data/traits/staubsprinter.tres",
	"res://data/traits/nachzuegler_turbo.tres",
	"res://data/traits/torbrecher.tres",
	"res://data/traits/chaosjunkie.tres",
	"res://data/traits/aussenseiteraura.tres",
]

@onready var _hud: Control = $HUD
@onready var _gui: Node = $GUIManager
@onready var _fade_overlay: ColorRect = $FadeOverlay
@onready var _nodes: Control = $Body/RaceOfferSelectPanel
@onready var _pre: Control = $Body/PreRacePanel
@onready var _bet: Control = $Body/BettingPanel
@onready var _race: Control = $Body/RaceScene
@onready var _res: Control = $Body/ResultPanel
@onready var _stable: Control = $Body/StablePanel
@onready var _shop: Control = $Body/ShopPanel
@onready var _tooltip: Control = $TooltipPanel
@onready var _race_overlay: Control = $RaceOverlay
@onready var _unlock_panel: Control = $UnlockPanel

var _phase: Phase = Phase.PRE_RACE
var _assels: Array[AsselData] = []
var _track: TrackData
var _win_probs: PackedFloat32Array = PackedFloat32Array()
var _place_probs: PackedFloat32Array = PackedFloat32Array()
var _win_odds_dec: PackedFloat32Array = PackedFloat32Array()
var _place_odds_dec: PackedFloat32Array = PackedFloat32Array()
var _race_event_kinds: PackedStringArray = PackedStringArray()
var _telemetry := TelemetryLogger.new()
var _current_favorite_idx: int = 0
var _win_prob_at_bet: float = 0.0
var _total_events_this_run: int = 0
var _last_unlocks: PackedStringArray = PackedStringArray()
var _pending_end_transition: bool = false
var _run_successful_bets_total: int = 0
var _run_bet_types_used: Dictionary = {}
var _selected_node: Dictionary = {}


func _place_slots() -> int:
	return 3 if _assels.size() >= 5 else 2


func _ready() -> void:
	_assels = _load_assels()
	_inject_trait_variants()
	_telemetry.start_run()
	_run_successful_bets_total = 0
	_run_bet_types_used.clear()
	AudioManager.stop_event("music.soundtrack.loop")
	_gui.setup_layers(
		{
			&"node_select": _nodes,
			&"pre_race": _pre,
			&"betting": _bet,
			&"racing": _race,
			&"result": _res,
			&"stable": _stable,
			&"shop": _shop
		},
		{
			&"tooltip": _tooltip,
			&"race_overlay": _race_overlay,
			&"unlock_panel": _unlock_panel
		},
		_fade_overlay
	)
	RunState.budget_changed.connect(_on_budget)
	if _hud.has_method("set_budget"):
		_hud.set_budget(RunState.budget)
	if _hud.has_method("set_risk_level"):
		_hud.set_risk_level(_risk_label_from_budget(RunState.budget))
	if _nodes.has_signal("race_offer_confirmed"):
		_nodes.connect("race_offer_confirmed", Callable(self, "_on_race_offer_confirmed"))
	if _nodes.has_signal("help_requested"):
		_nodes.connect("help_requested", Callable(self, "_on_help_requested"))
	if _nodes.has_signal("help_cleared"):
		_nodes.connect("help_cleared", Callable(self, "_on_help_cleared"))
	_pre.connect("selection_confirmed", Callable(self, "_on_assel_picked"))
	_pre.connect("help_requested", Callable(self, "_on_help_requested"))
	_pre.connect("help_cleared", Callable(self, "_on_help_cleared"))
	_bet.connect("bets_confirmed", Callable(self, "_on_bets"))
	_bet.connect("help_requested", Callable(self, "_on_help_requested"))
	_bet.connect("help_cleared", Callable(self, "_on_help_cleared"))
	_res.acknowledged.connect(_on_result_ack)
	_unlock_panel.connect("acknowledged", Callable(self, "_on_unlock_ack"))
	_stable.choice_picked.connect(_on_stable_choice)
	_shop.upgrade_picked.connect(_on_upgrade)
	_race.race_completed.connect(_on_race_done)
	_race.race_event_kind.connect(_on_race_event_kind)
	_race.player_rank_updated.connect(_on_player_rank_updated)
	_race.special_phase_changed.connect(_on_special_phase_changed)
	if _race.has_method("set_announcement_sink"):
		_race.set_announcement_sink(_on_race_announce)
	RunState.run_ended.connect(_on_run_ended_signal)
	_enter_node_select()


func _load_assels() -> Array[AsselData]:
	var out: Array[AsselData] = []
	for p in ASSEL_PATHS:
		var r := load(p)
		if r is AsselData:
			out.append(r)
	return out


func _inject_trait_variants() -> void:
	if _assels.is_empty():
		return
	var trait_pool: Array[TraitData] = []
	for path in TRAIT_VARIANT_PATHS:
		var tr_res := load(path)
		if tr_res is TraitData:
			trait_pool.append(tr_res)
	if trait_pool.is_empty():
		return
	for i in _assels.size():
		var base_assel := _assels[i]
		var cloned := base_assel.duplicate(true) as AsselData
		var roll := RunState.rng.randf()
		if roll < 0.6:
			var pick := trait_pool[RunState.rng.randi_range(0, trait_pool.size() - 1)]
			var has_trait := false
			for t in cloned.traits:
				if t != null and t.trait_key == pick.trait_key:
					has_trait = true
					break
			if not has_trait:
				cloned.traits.append(pick)
		_assels[i] = cloned


func _pick_track() -> void:
	var r := RunBranchResolver.resolve_for_next_race(RunState)
	_selected_node = r["node"]
	_track = r["track"]


func _set_phase(p: Phase) -> void:
	_phase = p
	_gui.call("switch_base", _phase_key(p))
	_gui.call("set_overlay_visible", &"race_overlay", p == Phase.RACING)
	_on_help_cleared()
	_sync_music_for_phase(p)


func _phase_key(p: Phase) -> StringName:
	match p:
		Phase.NODE_SELECT:
			return &"node_select"
		Phase.PRE_RACE:
			return &"pre_race"
		Phase.BETTING:
			return &"betting"
		Phase.RACING:
			return &"racing"
		Phase.RESULT:
			return &"result"
		Phase.STABLE:
			return &"stable"
		Phase.SHOP:
			return &"shop"
		_:
			return &"pre_race"


func _enter_node_select() -> void:
	if RunState.race_offers.is_empty():
		RunState.call("_generate_race_offers")
	if _nodes.has_method("present"):
		_nodes.call("present", RunState.race_offers)
	if _hud.has_method("set_climate_timeline"):
		_hud.set_climate_timeline(RunState.climate_streak_type, RunState.climate_streak_remaining)
	_set_phase(Phase.NODE_SELECT)


func _on_race_offer_confirmed(offer: Dictionary) -> void:
	if offer.is_empty():
		return
	RunState.set_player_chosen_race_offer(offer)
	_pick_track()
	_enter_pre_race()


func _enter_pre_race() -> void:
	RunState.reset_race_temporary_modifiers()
	var pre_event := RunEventSystem.pick_pre_race_event(
		_track,
		RunState.rng,
		GameState.unlocked_event_keys(),
		RunState.climate_streak_type
	)
	RunState.last_pre_race_event_id = str(pre_event.get("id", ""))
	var pre_reasons := RunEventSystem.apply_pre_race_event(pre_event, RunState)
	RunState.last_event_reason_lines = pre_reasons
	if _hud.has_method("set_race_info"):
		_hud.set_race_info(RunState.current_race_index + 1, RunState.RACES_PER_RUN)
	if _hud.has_method("set_special_phase"):
		_hud.set_special_phase(0, 0, false)
	if _hud.has_method("set_track_info"):
		_hud.set_track_info(_track)
	if _hud.has_method("set_risk_level"):
		var risk_key := str(_selected_node.get("risk", "balanced"))
		var climate_word := _localized_climate_word(RunState.climate_streak_type)
		_hud.set_risk_level(
			tr("UI_HUD_RISK_PRE_RACE_LINE")
			% [
				_localized_node_risk(risk_key),
				RunState.pressure_level(),
				climate_word,
				RunState.climate_streak_remaining
			]
		)
	if _hud.has_method("set_climate_timeline"):
		_hud.set_climate_timeline(RunState.climate_streak_type, RunState.climate_streak_remaining)
	if _hud.has_method("flash_announcement"):
		var pre_title := tr(str(pre_event.get("title_key", "")))
		var pre_desc := tr(str(pre_event.get("desc_key", "")))
		_hud.flash_announcement(
			tr("HUD_ANNOUNCE_PRE_EVENT") % [pre_title, pre_desc, RunState.player_training_summary(), RunState.aftereffect_summary()]
		)
	_set_phase(Phase.PRE_RACE)
	_pre.present(_assels, _track, RunState.player_assel_index)
	AudioManager.play_event("ambience.heat_lamp.buzz", {"volume_db": -18.0})


func _on_assel_picked(idx: int) -> void:
	RunState.player_assel_index = idx
	AudioManager.play_event("bet.odds.reveal")
	VfxManager.spawn_event("vfx.ui.selection_ring", _pre, {"size_px": 26.0})
	_recompute_odds()
	_set_phase(Phase.BETTING)
	_bet.present(_assels, _track, RunState.budget, _win_odds_dec, _place_odds_dec, _place_slots(), _win_probs)


func _recompute_odds() -> void:
	var pack: Dictionary = OddsCalculator.compute_betting_odds_arrays(
		_assels, _track, RunState, RunState.rng, 1.0
	)
	_win_probs = pack["win_probs"]
	_place_probs = pack["place_probs"]
	_win_odds_dec = pack["win_odds"]
	_place_odds_dec = pack["place_odds"]
	_current_favorite_idx = int(pack["favorite_idx"])


func _on_bets(win_idx: int, win_stake: int, place_idx: int, place_stake: int, extra_bets: Dictionary) -> void:
	var extra_stake := maxi(0, int(extra_bets.get("stake", 0)))
	var total := win_stake + place_stake + extra_stake
	if total > RunState.budget:
		return
	RunState.win_bet_target = win_idx
	RunState.win_bet_stake = win_stake
	RunState.place_bet_target = place_idx
	RunState.place_bet_stake = place_stake
	RunState.extra_bets = extra_bets.duplicate(true)
	if win_stake > 0:
		_run_bet_types_used["bet.win"] = true
	if place_stake > 0:
		_run_bet_types_used["bet.place"] = true
	if extra_stake > 0:
		var extra_type := int(extra_bets.get("type", 0))
		var bet_key := "bet.top2"
		match extra_type:
			0:
				bet_key = "bet.top2"
			1:
				bet_key = "bet.underdog_win"
			2:
				bet_key = "bet.split_checkpoint"
			3:
				bet_key = "bet.trigger_event"
			_:
				bet_key = "bet.top2"
		_run_bet_types_used[bet_key] = true
		if extra_type in [1, 3]:
			RunState.add_pressure(4)
	RunState.pressure_at_bet_time = RunState.pressure_value
	RunState.budget -= total
	RunState.cached_win_odds = _win_odds_dec[win_idx] if win_idx < _win_odds_dec.size() else 2.0
	RunState.cached_place_odds = _place_odds_dec[place_idx] if place_idx < _place_odds_dec.size() else 1.5
	RunState.last_win_prob = _win_probs[win_idx] if win_idx < _win_probs.size() else 0.15
	_win_prob_at_bet = RunState.last_win_prob
	RunState.last_race_event_log.clear()
	_race_event_kinds.clear()
	AudioManager.play_event("bet.placed")
	AudioManager.play_event("race.countdown.tick")
	AudioManager.play_event("race.start")
	VfxManager.spawn_event("vfx.race.speed_trail", _race, {"size_px": 34.0, "duration": 0.28})
	_set_phase(Phase.RACING)
	var names := PackedStringArray()
	for a in _assels:
		names.append(a.localized_name())
	var turn_n := _track.turn_count if _track != null else -1
	_race_overlay.call("begin_race", names, RunState.player_assel_index, turn_n)
	var race_seed := 0
	if GameState.use_fixed_seed and GameState.master_seed != 0:
		race_seed = int(GameState.master_seed) + RunState.current_race_index * 977
	_race.prepare(_assels, _track, RunState, RunState.player_assel_index, race_seed)
	_race.start_race()


func _on_race_announce(t: String) -> void:
	if _hud.has_method("flash_announcement"):
		_hud.flash_announcement(t)
	RunState.last_race_event_log.append(t)
	_race_overlay.call("add_event_line", t)


func _on_race_event_kind(kind: String) -> void:
	_race_event_kinds.append(kind)
	_total_events_this_run += 1
	_race_overlay.call("set_trigger", kind)
	RacePresentation.play_mid_race_event_sfx(kind)
	match kind:
		"drop":
			VfxManager.spawn_event("vfx.race.wet_splash", _race, {"size_px": 22.0})
		"heat":
			VfxManager.spawn_event("vfx.weather.lamp_heat_shimmer", _race, {"size_px": 40.0, "duration": 0.45})
		"gravel":
			VfxManager.spawn_event("vfx.race.dust_gravel_kick", _race, {"size_px": 24.0})
		"food":
			VfxManager.spawn_event("vfx.race.trait_proc_pop", _race, {"size_px": 22.0})
		"pack":
			VfxManager.spawn_event("vfx.race.stumble_wobble_star", _race, {"size_px": 24.0})
		"draft":
			VfxManager.spawn_event("vfx.race.speed_trail", _race, {"size_px": 28.0, "duration": 0.2})
		_:
			pass


func _on_player_rank_updated(rank_human: int) -> void:
	_race_overlay.call("set_player_position", rank_human)


func _on_special_phase_changed(phase_idx: int, phase_total: int) -> void:
	if _hud.has_method("set_special_phase"):
		_hud.set_special_phase(phase_idx, phase_total, true)
	if RunState.special_rule_flags.has("rule_boss_phases") and _race_overlay.has_method("set_boss_phase_rule"):
		_race_overlay.call("set_boss_phase_rule", phase_idx, phase_total)
	if _hud.has_method("flash_announcement"):
		_hud.flash_announcement(tr("UI_SPECIAL_RULE_PHASE") % [phase_idx, phase_total])
	AudioManager.play_event("sting.reward.reveal", {"volume_db": -5.0})
	VfxManager.spawn_event("vfx.transitions.race_intro_wipe", _race, {"size_px": 30.0, "duration": 0.25})


func _on_race_done(order: Array[int]) -> void:
	RunState.last_race_ended_as_boss = RunState.special_rule_flags.has("rule_boss_phases")
	RunState.last_race_placements = order
	RunState.apply_race_aftereffects(_race_event_kinds)
	RunState.last_checkpoint_leader = _race.checkpoint_leader_idx() if _race.has_method("checkpoint_leader_idx") else -1
	RunState.last_race_event_count = _race.mid_event_trigger_count() if _race.has_method("mid_event_trigger_count") else _race_event_kinds.size()
	var player_rank := order.find(RunState.player_assel_index) + 1
	var post_event := RunEventSystem.pick_post_race_event(
		_track,
		player_rank,
		RunState.rng,
		GameState.unlocked_event_keys()
	)
	RunState.last_post_race_event_id = str(post_event.get("id", ""))
	var post_reasons := RunEventSystem.apply_post_race_event(post_event, RunState, player_rank)
	for line in post_reasons:
		RunState.last_event_reason_lines.append(line)
	var player_won := not order.is_empty() and order[0] == RunState.player_assel_index
	if player_won:
		AudioManager.play_event("race.crowd.cheer.win")
		AudioManager.play_event("sting.victory.short")
		AudioManager.play_event("run.victory.popup")
		VfxManager.spawn_event("vfx.ui.victory_burst", _res, {"size_px": 36.0, "duration": 0.4})
	else:
		AudioManager.play_event("race.crowd.cheer.small")
		AudioManager.play_event("sting.defeat.short")
		AudioManager.play_event("run.defeat.popup")
		VfxManager.spawn_event("vfx.ui.defeat_poof", _res, {"size_px": 32.0, "duration": 0.35})
	_set_phase(Phase.RESULT)
	_race_overlay.call("show_finish", order)
	var payload := _build_result_payload(order, post_event)
	_res.call("present_data", payload)


func _race_kind_for_telemetry() -> String:
	if RunState.special_rule_flags.has("rule_boss_phases"):
		return "boss"
	if RunState.special_rule_flags.has("rule_elite_risk"):
		return "elite"
	if RunState.special_rule_flags.has("rule_blackout"):
		return "blackout"
	return "standard"


func _build_result_payload(order: Array[int], post_event: Dictionary) -> Dictionary:
	if order.is_empty():
		return {
			"title": tr("RESULT_TITLE"),
			"outcome": tr("RESULT_EMPTY"),
			"summary": "",
			"events": "",
			"why": ""
		}
	var summary_lines: Array[String] = []
	var event_lines: Array[String] = []
	var why_lines: Array[String] = []
	var fallback_assel := _assels[0] if not _assels.is_empty() and _assels[0] != null else null
	var win_target_assel := (
		_assels[RunState.win_bet_target]
		if RunState.win_bet_target >= 0 and RunState.win_bet_target < _assels.size() and _assels[RunState.win_bet_target] != null
		else fallback_assel
	)
	var place_target_assel := (
		_assels[RunState.place_bet_target]
		if RunState.place_bet_target >= 0 and RunState.place_bet_target < _assels.size() and _assels[RunState.place_bet_target] != null
		else fallback_assel
	)
	summary_lines.append(tr("RESULT_SECTION_PLACEMENTS"))
	var rank := 1
	for idx in order:
		if idx >= 0 and idx < _assels.size():
			var mark := " ★" if idx == RunState.player_assel_index else ""
			summary_lines.append(tr("RESULT_PLACEMENT_LINE") % [rank, _assels[idx].localized_name(), mark])
			rank += 1
	var winner: int = order[0]
	var player_won := winner == RunState.player_assel_index
	var win_hit := RunState.win_bet_target == winner
	var place_hit := false
	var place_slot_count := _place_slots()
	for i in mini(place_slot_count, order.size()):
		if RunState.place_bet_target == order[i]:
			place_hit = true
			break
	var budget_before_payout := RunState.budget
	var payout := 0
	if win_hit:
		payout += OddsCalculator.integer_payout_from_decimal_odds(RunState.win_bet_stake, RunState.cached_win_odds)
		_run_successful_bets_total += 1
	if place_hit:
		payout += OddsCalculator.integer_payout_from_decimal_odds(RunState.place_bet_stake, RunState.cached_place_odds)
		_run_successful_bets_total += 1
	var extra_result := _resolve_extra_bet(order)
	payout += int(extra_result.get("payout", 0))
	if bool(extra_result.get("hit", false)):
		_run_successful_bets_total += 1
	var pressure_delta := RunState.pressure_value - RunState.pressure_at_bet_time
	payout += RunState.race_temp_reward_bonus
	var place_payout := OddsCalculator.integer_payout_from_decimal_odds(RunState.place_bet_stake, RunState.cached_place_odds) if place_hit else 0
	RunState.budget += payout
	var stake_total := RunState.win_bet_stake + RunState.place_bet_stake + int(RunState.extra_bets.get("stake", 0))
	summary_lines.append(tr("RESULT_SECTION_PRESSURE"))
	summary_lines.append(
		tr("RESULT_PRESSURE_SUMMARY")
		% [RunState.pressure_value, RunState.pressure_level(), pressure_delta]
	)
	summary_lines.append(tr("RESULT_PRESSURE_HINT_EVENTS"))
	summary_lines.append(tr("RESULT_SECTION_BETTING"))
	summary_lines.append(
		tr("RESULT_BET_WIN_LINE")
		% [
			win_target_assel.localized_name() if win_target_assel != null else tr("COMMON_DASH"),
			RunState.win_bet_stake,
			tr("RESULT_HIT") if win_hit else tr("RESULT_MISS")
		]
	)
	summary_lines.append(
		tr("RESULT_BET_PLACE_LINE")
		% [
			place_target_assel.localized_name() if place_target_assel != null else tr("COMMON_DASH"),
			RunState.place_bet_stake,
			tr("RESULT_HIT") if place_hit else tr("RESULT_MISS")
		]
	)
	summary_lines.append(tr("RESULT_PLACE_RULE") % place_slot_count)
	if int(RunState.extra_bets.get("stake", 0)) > 0:
		summary_lines.append(str(extra_result.get("line", tr("RESULT_EXTRA_BET_NONE"))))
	summary_lines.append(tr("RESULT_STABLE_BUILD") % RunState.player_training_summary())
	summary_lines.append(tr("RESULT_AFTEREFFECT") % RunState.aftereffect_summary())
	summary_lines.append(tr("RESULT_PAYOUT") % [payout, stake_total])
	if win_hit:
		summary_lines.append(tr("RESULT_WIN_ODDS") % RunState.cached_win_odds)
	if place_hit:
		summary_lines.append(tr("RESULT_PLACE_ODDS") % RunState.cached_place_odds)
	if RunState.race_temp_reward_bonus > 0:
		summary_lines.append(tr("RESULT_EVENT_REWARD_BONUS") % RunState.race_temp_reward_bonus)
	if payout > stake_total:
		summary_lines.append(tr("RESULT_NET_GAIN"))
	elif payout == 0:
		summary_lines.append(tr("RESULT_NET_LOSS"))
	event_lines.append(
		tr("RESULT_EVENT_HEADER")
		% [
			tr(str(post_event.get("title_key", ""))),
			tr(str(post_event.get("desc_key", "")))
		]
	)
	for reason_line in RunState.last_event_reason_lines:
		event_lines.append("• %s" % reason_line)
	var picked := (
		_assels[RunState.win_bet_target]
		if RunState.win_bet_target >= 0 and RunState.win_bet_target < _assels.size() and _assels[RunState.win_bet_target] != null
		else (
			_assels[RunState.player_assel_index]
			if RunState.player_assel_index >= 0 and RunState.player_assel_index < _assels.size() and _assels[RunState.player_assel_index] != null
			else fallback_assel
		)
	)
	if picked != null:
		why_lines.append(OddsCalculator.explain_odds(picked, _track, RunState, RunState.win_bet_target))
	why_lines.append(
		tr("RESULT_WHY_LINE")
		% [
			RunState.last_win_prob * 100.0,
			track_fit_score_hint(picked) if picked != null else tr("RESULT_WHY_FIT_LOW"),
			_track.localized_name() if _track != null else tr("COMMON_DASH")
		]
	)
	var pm := PostMortem.build_lines(
		_track,
		_assels[RunState.player_assel_index],
		RunState.player_assel_index,
		order,
		_race_event_kinds
	)
	for l in pm:
		why_lines.append("• %s" % l)
	_telemetry.record_race({
		"favorite_won": winner == _current_favorite_idx,
		"bet_on_favorite": RunState.win_bet_target == _current_favorite_idx,
		"bet_on_outsider": _win_prob_at_bet < 0.2,
		"place_stake": RunState.place_bet_stake,
		"place_payout": place_payout,
		"event_kinds": _race_event_kinds,
		"race_kind": _race_kind_for_telemetry(),
		"extra_bet_stake": int(RunState.extra_bets.get("stake", 0)),
		"extra_bet_hit": bool(extra_result.get("hit", false)),
		"extra_bet_payout": int(extra_result.get("payout", 0)),
	})
	_telemetry.append_race_jsonl({
		"race_index": RunState.current_race_index,
		"budget_before_payout": budget_before_payout,
		"budget_after": RunState.budget,
		"stake_total": stake_total,
		"payout_total": payout,
		"winner_idx": winner,
		"favorite_idx": _current_favorite_idx,
		"favorite_won": winner == _current_favorite_idx,
		"win_hit": win_hit,
		"place_hit": place_hit,
		"pressure": RunState.pressure_value,
		"place_slots": place_slot_count,
		"race_kind": _race_kind_for_telemetry(),
		"extra_bet_stake": int(RunState.extra_bets.get("stake", 0)),
		"extra_bet_hit": bool(extra_result.get("hit", false)),
	})
	var outcome := tr("UI_RESULT_OUTCOME_WIN") if player_won else tr("UI_RESULT_OUTCOME_LOSS")
	if RunState.budget <= 0:
		outcome += " " + tr("RESULT_BANKRUPT").replace("[b]", "").replace("[/b]", "")
	return {
		"title": tr("RESULT_TITLE"),
		"outcome": outcome,
		"summary": "\n".join(summary_lines),
		"events": "\n".join(event_lines),
		"why": "\n".join(why_lines)
	}


func track_fit_score_hint(a: AsselData) -> String:
	var fit := OddsCalculator.track_fit_score(a, _track, RunState.moisture_fit_bonus + RunState.event_moisture_mod)
	if fit >= 4.2:
		return tr("RESULT_WHY_FIT_HIGH")
	if fit >= 3.4:
		return tr("RESULT_WHY_FIT_MID")
	return tr("RESULT_WHY_FIT_LOW")


func _resolve_extra_bet(order: Array[int]) -> Dictionary:
	var stake := maxi(0, int(RunState.extra_bets.get("stake", 0)))
	if stake <= 0:
		return {"hit": false, "payout": 0, "line": tr("RESULT_EXTRA_BET_NONE")}
	var btype := int(RunState.extra_bets.get("type", 0))
	var target := int(RunState.extra_bets.get("target", -1))
	var hit := false
	var mult := 1.0
	var label := tr("UI_BET_TYPE_TOP2")
	match btype:
		0:
			label = tr("UI_BET_TYPE_TOP2")
			mult = 1.6
			hit = order.find(target) >= 0 and order.find(target) < 2
		1:
			label = tr("UI_BET_TYPE_UNDERDOG")
			mult = 3.8
			hit = order.size() > 0 and order[0] == target and target != _current_favorite_idx
		2:
			label = tr("UI_BET_TYPE_CHECKPOINT")
			mult = 2.5
			hit = target >= 0 and target == RunState.last_checkpoint_leader
		3:
			label = tr("UI_BET_TYPE_EVENT_TRIGGER")
			mult = 2.1
			hit = RunState.last_race_event_count >= 2
		_:
			hit = false
	if RunState.special_rule_flags.has("rule_risk_payout"):
		mult += 0.3
	var payout := OddsCalculator.integer_payout_from_decimal_odds(stake, mult) if hit else 0
	var state_text := tr("RESULT_HIT") if hit else tr("RESULT_MISS")
	return {
		"hit": hit,
		"payout": payout,
		"line": tr("RESULT_EXTRA_BET_LINE") % [label, stake, state_text, payout]
	}


func _on_result_ack() -> void:
	if _pending_end_transition:
		return
	if RunState.budget <= 0:
		RunState.end_screen_won = false
		_finalize_telemetry(false, tr("END_REASON_BANKRUPT_SHORT"))
		RunState.end_screen_reason = tr("END_REASON_BANKRUPT") % _end_reason_with_unlocks()
		if _last_unlocks.is_empty():
			get_tree().change_scene_to_file("res://scenes/meta/game_over_screen.tscn")
			return
		_pending_end_transition = true
		_gui.call("push_modal", &"unlock_panel")
		_unlock_panel.call("present", _last_unlocks, tr("UI_UNLOCK_REASON_END_RUN"))
		return
	if RunState.current_race_index >= RunState.RACES_PER_RUN - 1:
		RunState.end_screen_won = true
		_finalize_telemetry(true, tr("END_REASON_VICTORY_SHORT"))
		RunState.end_screen_reason = tr("END_REASON_VICTORY") % _end_reason_with_unlocks()
		if _last_unlocks.is_empty():
			get_tree().change_scene_to_file("res://scenes/meta/game_over_screen.tscn")
			return
		_pending_end_transition = true
		_gui.call("push_modal", &"unlock_panel")
		_unlock_panel.call("present", _last_unlocks, tr("UI_UNLOCK_REASON_END_RUN"))
		return
	_set_phase(Phase.STABLE)
	_stable.present(_assels[RunState.player_assel_index], RunState.player_training_summary())


func _on_stable_choice(choice_id: String) -> void:
	RunState.apply_stable_choice(choice_id)
	var offers := RewardGenerator.pick_shop_offers(RunState, RunState.rng, GameState.unlocked_relic_keys())
	_set_phase(Phase.SHOP)
	_shop.present(offers)


func _on_upgrade(u: UpgradeData) -> void:
	RunState.apply_upgrade(u)
	AudioManager.play_event("shop.upgrade.choose")
	VfxManager.spawn_event("vfx.rewards.reward_sparkle", _shop, {"size_px": 26.0, "duration": 0.35})
	RunState.advance_after_shop()
	if RunState.is_run_finished():
		return
	_enter_node_select()


func _on_unlock_ack() -> void:
	_gui.call("pop_modal", &"unlock_panel")
	_pending_end_transition = false
	get_tree().change_scene_to_file("res://scenes/meta/game_over_screen.tscn")


func _on_run_ended_signal(_won: bool, _reason: String) -> void:
	pass


func _on_budget(v: int) -> void:
	if _hud.has_method("set_budget"):
		_hud.set_budget(v)
	if _hud.has_method("set_risk_level"):
		_hud.set_risk_level(_risk_label_from_budget(v))


func _on_help_requested(title_key: String, body_key: String, screen_pos: Vector2) -> void:
	_gui.call("set_overlay_visible", &"tooltip", true)
	_tooltip.call("show_tooltip", tr(title_key), tr(body_key), screen_pos)


func _on_help_cleared() -> void:
	_tooltip.call("hide_tooltip")
	_gui.call("set_overlay_visible", &"tooltip", false)


func _finalize_telemetry(won: bool, end_reason_short: String) -> void:
	_telemetry.finish_run(won)
	RunState.last_telemetry_summary = _telemetry.brief_summary()
	_last_unlocks = GameState.register_run_result(
		won,
		RunState.budget,
		end_reason_short,
		_total_events_this_run,
		{
			"races_finished": RunState.current_race_index + 1,
			"successful_bets": _run_successful_bets_total,
			"bet_types_used": _run_bet_types_used.size(),
			"challenge_won": false
		}
	)
	_telemetry.append_snapshot_to_user_log({
		"won": won,
		"budget_end": RunState.budget,
		"race_index_end": RunState.current_race_index,
		"events_seen_total": _total_events_this_run,
		"unlocks": _last_unlocks
	})


func _risk_label_from_budget(v: int) -> String:
	# Schwellen an RunState.START_BUDGET (18): knapp/unter Mittel/oben — vgl. docs/balance_ui_dependencies.md
	var econ_key := "UI_HUD_ECON_HIGH" if v <= 6 else ("UI_HUD_ECON_MID" if v <= 12 else "UI_HUD_ECON_LOW")
	return tr("UI_HUD_RISK_BUDGET_LINE") % [tr(econ_key), RunState.pressure_level()]


func _localized_node_risk(risk: String) -> String:
	match risk:
		"safe":
			return tr("UI_NODE_RISK_SAFE")
		"risky":
			return tr("UI_NODE_RISK_RISKY")
		_:
			return tr("UI_NODE_RISK_BALANCED")


func _localized_climate_word(climate: String) -> String:
	match climate:
		"wet":
			return tr("UI_CLIMATE_WET")
		"dry":
			return tr("UI_CLIMATE_DRY")
		"mixed":
			return tr("UI_CLIMATE_MIXED")
		_:
			return climate


func _end_reason_with_unlocks() -> String:
	var parts: Array[String] = [RunState.last_telemetry_summary]
	var reward := GameState.get_last_run_reward_breakdown()
	parts.append("Terrarium-Wissen: +%d (Kontostand: %d)" % [int(reward.get("total_tw", 0)), GameState.get_tw_balance()])
	if not _last_unlocks.is_empty():
		var pretty: Array[String] = []
		for u in _last_unlocks:
			pretty.append(_localized_unlock_label(str(u)))
		parts.append(tr("END_UNLOCKS_LINE") % ", ".join(pretty))
	return "\n".join(parts)


func _localized_unlock_label(raw_unlock: String) -> String:
	var chunks := raw_unlock.split(":")
	if chunks.size() != 2:
		return raw_unlock
	var category := chunks[0]
	var key := chunks[1]
	if category == "meta":
		return GameState.localized_meta_unlock_label(key)
	match category:
		"tracks":
			return tr("UNLOCK_TRACK_%s" % key.to_upper())
		"relics":
			return tr("UNLOCK_RELIC_%s" % key.to_upper())
		"traits":
			return tr("UNLOCK_TRAIT_%s" % key.to_upper())
		"events":
			return tr("UNLOCK_EVENT_%s" % key.to_upper())
		_:
			return raw_unlock


func _sync_music_for_phase(p: Phase) -> void:
	const ST := "music.soundtrack.loop"
	const SHOP_M := "music.shop.loop"
	if p != Phase.SHOP and AudioManager.has_event(SHOP_M):
		AudioManager.stop_event(SHOP_M)
	match p:
		Phase.RACING:
			var db := -9.0
			if RunState.special_rule_flags.has("rule_boss_phases"):
				db = -15.0
			if AudioManager.has_event(ST):
				AudioManager.play_event(ST, {"volume_db": db})
		Phase.SHOP:
			if AudioManager.has_event("music.shop.loop"):
				if AudioManager.has_event(ST):
					AudioManager.stop_event(ST)
				AudioManager.play_event("music.shop.loop", {"volume_db": -10.0})
			elif AudioManager.has_event(ST):
				AudioManager.stop_event(ST)
		Phase.STABLE:
			if AudioManager.has_event(ST):
				AudioManager.play_event(ST, {"volume_db": -16.0})
		_:
			if AudioManager.has_event(ST):
				AudioManager.play_event(ST, {"volume_db": -16.0})
