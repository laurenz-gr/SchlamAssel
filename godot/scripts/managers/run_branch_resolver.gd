extends RefCounted
class_name RunBranchResolver

const TRACK_MOOS := "res://data/tracks/feuchtes_moosoval.tres"
const TRACK_KORK := "res://data/tracks/korkspirale.tres"
const TRACK_KIES := "res://data/tracks/kiesrinne.tres"
const TRACK_KARTON := "res://data/tracks/schuhkarton_sprint.tres"
const TRACK_LAMPE := "res://data/tracks/lampenbahn.tres"

static func _game_state_node() -> Node:
	var loop := Engine.get_main_loop()
	if loop is SceneTree:
		var tree := loop as SceneTree
		if tree.root != null:
			return tree.root.get_node_or_null("GameState")
	return null


static func _has_track_unlock(track_key: String) -> bool:
	var gs := _game_state_node()
	if gs == null:
		return false
	return bool(gs.call("has_unlock", "tracks", track_key))


## Ermittelt die Strecken-Ressource für ein Rennangebot (ohne RunState zu mutieren).
static func candidate_track_path_for_offer(selected: Dictionary, run: RunState) -> String:
	var node_type := str(selected.get("type", "race"))
	var node_risk := str(selected.get("risk", "balanced"))
	if node_type == "boss":
		return TRACK_LAMPE
	if node_type == "elite":
		return TRACK_KIES if _has_track_unlock("kies") else TRACK_KORK
	match node_risk:
		"safe":
			return TRACK_MOOS
		"risky":
			return TRACK_LAMPE if run.current_race_index >= 1 else TRACK_KIES
		_:
			var mid: Array[String] = unlocked_mid_tracks()
			return mid[run.rng.randi_range(0, maxi(0, mid.size() - 1))]


static func resolve_for_next_race(run: RunState) -> Dictionary:
	if run.branch_locked_for_race_index == run.current_race_index and run.selected_track != null:
		var locked_track := run.selected_track as TrackData
		if locked_track != null:
			return {"track": locked_track, "node": run.last_branch_node.duplicate(true)}

	var selected: Dictionary
	if not run.player_chosen_race_offer.is_empty():
		selected = run.player_chosen_race_offer.duplicate(true)
		run.clear_player_chosen_race_offer()
	else:
		selected = auto_pick_race_offer(run)

	var candidate_path := str(selected.get("track_path", ""))
	if candidate_path.is_empty() or not ResourceLoader.exists(candidate_path):
		candidate_path = candidate_track_path_for_offer(selected, run)
	var node_type := str(selected.get("type", "race"))
	var node_risk := str(selected.get("risk", "balanced"))
	var track_res := load(candidate_path) as TrackData
	if track_res == null:
		track_res = load(TRACK_MOOS) as TrackData
	var track := track_res.duplicate(true) if track_res != null else TrackData.new()
	apply_climate_to_track(track, run)
	var mods := derive_track_modifiers(run, track, node_type, node_risk)
	var rules := derive_special_rules(run, node_type, node_risk)
	run.set_active_track_context(mods, rules)
	if node_risk == "risky":
		run.add_pressure(8)
	elif node_risk == "safe":
		run.reduce_pressure(4)
	run.selected_track = track
	run.last_branch_node = selected.duplicate(true)
	run.branch_locked_for_race_index = run.current_race_index
	return {"track": track, "node": selected}


static func auto_pick_race_offer(run: RunState) -> Dictionary:
	if run.race_offers.is_empty():
		return {"type": "race", "risk": "balanced", "track_path": TRACK_MOOS}
	var best: Dictionary = run.race_offers[0]
	var best_score := -999.0
	for node in run.race_offers:
		var risk := str(node.get("risk", "balanced"))
		var score := 0.0
		match risk:
			"safe":
				score += 1.2 if run.budget <= 10 else 0.3
			"balanced":
				score += 1.0
			"risky":
				score += 1.4 if run.budget >= 12 else 0.4
		score += (0.3 if str(node.get("type", "")) == "elite" and run.budget >= 14 else 0.0)
		score += (0.45 if str(node.get("type", "")) == "boss" else 0.0)
		score -= float(run.pressure_level()) * (0.25 if risk == "risky" else 0.0)
		score += run.rng.randf() * 0.3
		if score > best_score:
			best_score = score
			best = node
	return best


static func apply_climate_to_track(track: TrackData, run: RunState) -> void:
	match run.climate_streak_type:
		"wet":
			track.humidity = clampf(track.humidity + 0.16, 0.0, 1.0)
			track.temperature = clampf(track.temperature - 0.07, 0.0, 1.0)
		"dry":
			track.humidity = clampf(track.humidity - 0.14, 0.0, 1.0)
			track.temperature = clampf(track.temperature + 0.08, 0.0, 1.0)
		_:
			pass


static func derive_track_modifiers(run: RunState, track: TrackData, node_type: String, node_risk: String) -> PackedStringArray:
	var mods := PackedStringArray()
	if run.climate_streak_type == "wet":
		mods.append("trackmod.wet_pockets")
	elif run.climate_streak_type == "dry":
		mods.append("trackmod.dust_lanes")
	if track.temperature > 0.6:
		mods.append("trackmod.lamp_hotspots")
	if node_risk == "risky" or node_type == "elite":
		mods.append("trackmod.bait_checkpoints")
	if node_type == "boss":
		mods.append("trackmod.toy_tunnels")
	return mods


static func derive_special_rules(run: RunState, node_type: String, node_risk: String) -> PackedStringArray:
	var rules := PackedStringArray()
	if node_type == "elite":
		rules.append("rule_elite_risk")
	if node_type == "boss":
		rules.append("rule_boss_phases")
	if node_type == "event" and run.rng.randf() < 0.45:
		rules.append("rule_blackout")
	if node_risk == "risky":
		rules.append("rule_risk_payout")
	return rules


static func unlocked_mid_tracks() -> Array[String]:
	var out: Array[String] = [TRACK_KORK]
	if _has_track_unlock("kies"):
		out.append(TRACK_KIES)
	if _has_track_unlock("karton"):
		out.append(TRACK_KARTON)
	return out
