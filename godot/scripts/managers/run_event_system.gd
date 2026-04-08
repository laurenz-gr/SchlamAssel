extends RefCounted
class_name RunEventSystem

const PRE_RACE_EVENTS: Array[Dictionary] = [
	{
		"id": "pre_stable_tonic",
		"title_key": "EVENT_PRE_STABLE_TONIC_TITLE",
		"desc_key": "EVENT_PRE_STABLE_TONIC_DESC",
		"weight": 1.2
	},
	{
		"id": "pre_odds_drift",
		"title_key": "EVENT_PRE_ODDS_DRIFT_TITLE",
		"desc_key": "EVENT_PRE_ODDS_DRIFT_DESC",
		"weight": 1.0,
		"requires_unlock": "pre_odds"
	},
	{
		"id": "pre_crowded_track",
		"title_key": "EVENT_PRE_CROWDED_TRACK_TITLE",
		"desc_key": "EVENT_PRE_CROWDED_TRACK_DESC",
		"weight": 1.0
	},
	{
		"id": "event_bookmaker_inspection",
		"title_key": "EVENT_BOOKMAKER_INSPECTION_TITLE",
		"desc_key": "EVENT_BOOKMAKER_INSPECTION_DESC",
		"weight": 0.75
	},
	{
		"id": "event_power_outage",
		"title_key": "EVENT_POWER_OUTAGE_TITLE",
		"desc_key": "EVENT_POWER_OUTAGE_DESC",
		"weight": 0.7
	},
	{
		"id": "event_humidity_burst",
		"title_key": "EVENT_HUMIDITY_BURST_TITLE",
		"desc_key": "EVENT_HUMIDITY_BURST_DESC",
		"weight": 0.9
	},
	{
		"id": "event_sponsor_dare",
		"title_key": "EVENT_SPONSOR_DARE_TITLE",
		"desc_key": "EVENT_SPONSOR_DARE_DESC",
		"weight": 0.65
	},
	{
		"id": "event_bookmaker_overtime",
		"title_key": "EVENT_BOOKMAKER_OVERTIME_TITLE",
		"desc_key": "EVENT_BOOKMAKER_OVERTIME_DESC",
		"weight": 0.95,
		"requires_unlock": "pool_bookmaker_nights"
	},
	{
		"id": "event_vapor_lock_practice",
		"title_key": "EVENT_VAPOR_LOCK_PRACTICE_TITLE",
		"desc_key": "EVENT_VAPOR_LOCK_PRACTICE_DESC",
		"weight": 0.88,
		"requires_unlock": "pool_terrarium_hazards"
	}
]

const POST_RACE_EVENTS: Array[Dictionary] = [
	{
		"id": "post_sponsor_tip",
		"title_key": "EVENT_POST_SPONSOR_TIP_TITLE",
		"desc_key": "EVENT_POST_SPONSOR_TIP_DESC",
		"weight": 1.0
	},
	{
		"id": "post_repair_costs",
		"title_key": "EVENT_POST_REPAIR_COSTS_TITLE",
		"desc_key": "EVENT_POST_REPAIR_COSTS_DESC",
		"weight": 0.9
	},
	{
		"id": "post_fan_bonus",
		"title_key": "EVENT_POST_FAN_BONUS_TITLE",
		"desc_key": "EVENT_POST_FAN_BONUS_DESC",
		"weight": 0.8,
		"requires_unlock": "post_bonus"
	},
	{
		"id": "event_feeder_spill",
		"title_key": "EVENT_FEEDER_SPILL_TITLE",
		"desc_key": "EVENT_FEEDER_SPILL_DESC",
		"weight": 0.75
	},
	{
		"id": "event_rival_sabotage",
		"title_key": "EVENT_RIVAL_SABOTAGE_TITLE",
		"desc_key": "EVENT_RIVAL_SABOTAGE_DESC",
		"weight": 0.6
	},
	{
		"id": "event_illegal_mod_deal",
		"title_key": "EVENT_ILLEGAL_MOD_DEAL_TITLE",
		"desc_key": "EVENT_ILLEGAL_MOD_DEAL_DESC",
		"weight": 0.45
	},
	{
		"id": "post_terranium_catchup_fee",
		"title_key": "EVENT_POST_TERRANIUM_CATCHUP_TITLE",
		"desc_key": "EVENT_POST_TERRANIUM_CATCHUP_DESC",
		"weight": 0.62,
		"requires_unlock": "pool_terrarium_hazards"
	}
]

const MID_EVENT_BASE_WEIGHTS: Dictionary = {
	"drop": 1.0,
	"heat": 1.0,
	"gravel": 1.0,
	"food": 1.0,
	"pack": 1.0,
	"draft": 0.5
}


static func pick_pre_race_event(
	track: TrackData,
	rng: RandomNumberGenerator,
	unlocked_event_keys: PackedStringArray,
	climate_streak_type: String = ""
) -> Dictionary:
	var pool: Array[Dictionary] = []
	for candidate in PRE_RACE_EVENTS:
		var unlock_key := str(candidate.get("requires_unlock", ""))
		if not unlock_key.is_empty() and not unlocked_event_keys.has(unlock_key):
			continue
		var copy := candidate.duplicate(true)
		var weight := float(copy.get("weight", 1.0))
		if track != null and track.temperature > 0.62 and copy["id"] == "pre_stable_tonic":
			weight += 0.3
		if track != null and track.event_chance > 0.18 and copy["id"] == "pre_crowded_track":
			weight += 0.35
		if climate_streak_type == "wet" and str(copy.get("id", "")) == "event_humidity_burst":
			weight += 0.28
		if climate_streak_type == "dry" and str(copy.get("id", "")) == "event_power_outage":
			weight += 0.22
		if climate_streak_type == "mixed" and str(copy.get("id", "")) == "event_sponsor_dare":
			weight += 0.12
		copy["weight"] = maxf(0.01, weight)
		pool.append(copy)
	if pool.is_empty():
		return PRE_RACE_EVENTS[0].duplicate(true)
	return _weighted_pick(pool, rng)


static func apply_pre_race_event(event_data: Dictionary, run: RunState) -> PackedStringArray:
	run.reset_race_temporary_modifiers()
	var reasons := PackedStringArray()
	match str(event_data.get("id", "")):
		"pre_stable_tonic":
			run.race_temp_player_speed_bonus += 0.35
			run.race_temp_player_cornering_bonus += 0.25
			reasons.append(TranslationServer.translate("EVENT_REASON_PRE_STABLE_TONIC"))
		"pre_odds_drift":
			run.race_temp_win_odds_mult *= 1.08
			run.race_temp_place_odds_mult *= 1.04
			run.race_temp_reward_bonus += 1
			reasons.append(TranslationServer.translate("EVENT_REASON_PRE_ODDS_DRIFT"))
		"pre_crowded_track":
			run.race_temp_event_chance_delta += 0.05
			run.race_temp_reward_bonus += 2
			reasons.append(TranslationServer.translate("EVENT_REASON_PRE_CROWDED_TRACK"))
		"event_bookmaker_inspection":
			if run.pressure_level() >= 2:
				run.budget = maxi(0, run.budget - 2)
				run.reduce_pressure(10)
				reasons.append(TranslationServer.translate("EVENT_REASON_BOOKMAKER_INSPECTION_PENALTY"))
			else:
				run.add_pressure(5)
				reasons.append(TranslationServer.translate("EVENT_REASON_BOOKMAKER_INSPECTION_PASS"))
		"event_power_outage":
			if not run.special_rule_flags.has("rule_blackout"):
				run.special_rule_flags.append("rule_blackout")
			run.race_temp_event_chance_delta += 0.02
			reasons.append(TranslationServer.translate("EVENT_REASON_POWER_OUTAGE"))
		"event_humidity_burst":
			run.climate_streak_type = "wet"
			run.climate_streak_remaining = maxi(run.climate_streak_remaining, 2)
			run.race_temp_player_speed_bonus += 0.12
			reasons.append(TranslationServer.translate("EVENT_REASON_HUMIDITY_BURST"))
		"event_sponsor_dare":
			run.race_temp_reward_bonus += 3
			run.add_pressure(6)
			reasons.append(TranslationServer.translate("EVENT_REASON_SPONSOR_DARE"))
		"event_bookmaker_overtime":
			run.race_temp_win_odds_mult *= 1.07
			run.race_temp_place_odds_mult *= 1.04
			run.add_pressure(4)
			reasons.append(TranslationServer.translate("EVENT_REASON_BOOKMAKER_OVERTIME"))
		"event_vapor_lock_practice":
			run.race_temp_player_cornering_bonus += 0.2
			run.race_temp_event_chance_delta += 0.03
			reasons.append(TranslationServer.translate("EVENT_REASON_VAPOR_LOCK_PRACTICE"))
		_:
			pass
	return reasons


static func pick_post_race_event(
	track: TrackData,
	player_rank: int,
	rng: RandomNumberGenerator,
	unlocked_event_keys: PackedStringArray
) -> Dictionary:
	var pool: Array[Dictionary] = []
	for candidate in POST_RACE_EVENTS:
		var unlock_key := str(candidate.get("requires_unlock", ""))
		if not unlock_key.is_empty() and not unlocked_event_keys.has(unlock_key):
			continue
		var copy := candidate.duplicate(true)
		var weight := float(copy.get("weight", 1.0))
		if copy["id"] == "post_fan_bonus" and player_rank <= 2:
			weight += 0.6
		if copy["id"] == "post_repair_costs" and track != null and track.hazards >= 3:
			weight += 0.5
		copy["weight"] = maxf(0.01, weight)
		pool.append(copy)
	if pool.is_empty():
		return POST_RACE_EVENTS[0].duplicate(true)
	return _weighted_pick(pool, rng)


static func apply_post_race_event(event_data: Dictionary, run: RunState, player_rank: int) -> PackedStringArray:
	var reasons := PackedStringArray()
	match str(event_data.get("id", "")):
		"post_sponsor_tip":
			var bonus := 2 if player_rank <= 3 else 1
			run.budget += bonus
			reasons.append(TranslationServer.translate("EVENT_REASON_POST_SPONSOR_TIP") % bonus)
		"post_repair_costs":
			var penalty := 1 if player_rank <= 3 else 2
			run.budget = maxi(0, run.budget - penalty)
			reasons.append(TranslationServer.translate("EVENT_REASON_POST_REPAIR_COSTS") % penalty)
		"post_fan_bonus":
			if player_rank <= 2:
				run.next_race_budget_bonus += 3
				reasons.append(TranslationServer.translate("EVENT_REASON_POST_FAN_BONUS"))
			else:
				reasons.append(TranslationServer.translate("EVENT_REASON_POST_FAN_BONUS_MISS"))
		"event_feeder_spill":
			if not run.active_track_mods.has("trackmod.bait_checkpoints"):
				run.active_track_mods.append("trackmod.bait_checkpoints")
			run.race_temp_reward_bonus += 1
			reasons.append(TranslationServer.translate("EVENT_REASON_FEEDER_SPILL"))
		"event_rival_sabotage":
			if player_rank <= 2:
				run.budget = maxi(0, run.budget - 2)
				run.add_pressure(4)
				reasons.append(TranslationServer.translate("EVENT_REASON_RIVAL_SABOTAGE_COST"))
			else:
				run.add_pressure(7)
				reasons.append(TranslationServer.translate("EVENT_REASON_RIVAL_SABOTAGE_DEBUFF"))
		"event_illegal_mod_deal":
			run.race_temp_player_speed_bonus += 0.18
			run.add_pressure(14)
			reasons.append(TranslationServer.translate("EVENT_REASON_ILLEGAL_MOD_DEAL"))
		"post_terranium_catchup_fee":
			var fee := 1 if player_rank <= 3 else 2
			run.budget = maxi(0, run.budget - fee)
			run.next_race_budget_bonus += 1
			reasons.append(TranslationServer.translate("EVENT_REASON_POST_TERRANIUM_CATCHUP") % fee)
		_:
			pass
	return reasons


static func pick_mid_race_event_kind(
	track: TrackData,
	assel_count: int,
	last_event_kind: String,
	rng: RandomNumberGenerator,
	unlocked_event_keys: PackedStringArray
) -> String:
	var weights := MID_EVENT_BASE_WEIGHTS.duplicate(true)
	weights["drop"] = float(weights["drop"]) + track.humidity * 1.6
	weights["heat"] = float(weights["heat"]) + track.temperature * 1.8
	weights["gravel"] = float(weights["gravel"]) + float(track.hazards) * 0.45
	weights["food"] = float(weights["food"]) + track.event_chance * 2.2
	weights["pack"] = float(weights["pack"]) + 0.7 + float(assel_count) * 0.05
	weights["draft"] = float(weights["draft"]) + float(track.turn_count) * 0.08

	match track.surface_type:
		TrackData.SurfaceType.MOSS:
			weights["drop"] = float(weights["drop"]) + 0.9
		TrackData.SurfaceType.GRAVEL:
			weights["gravel"] = float(weights["gravel"]) + 1.1
		TrackData.SurfaceType.CARDBOARD:
			weights["pack"] = float(weights["pack"]) + 0.6
		TrackData.SurfaceType.LAMP_ARENA:
			weights["heat"] = float(weights["heat"]) + 1.3
		_:
			pass

	if not unlocked_event_keys.has("mid_draft"):
		weights.erase("draft")

	if track != null and track.event_chance > 0.22:
		weights["pack"] = float(weights["pack"]) + 0.4
	if track != null and track.temperature > 0.65:
		weights["heat"] = float(weights["heat"]) + 0.5

	if not last_event_kind.is_empty() and weights.has(last_event_kind):
		weights[last_event_kind] = float(weights[last_event_kind]) * 0.18

	var total := 0.0
	for key in weights.keys():
		total += maxf(0.01, float(weights[key]))
	var roll := rng.randf() * total
	var ordered_keys := weights.keys()
	ordered_keys.sort()
	for key in ordered_keys:
		roll -= maxf(0.01, float(weights[key]))
		if roll <= 0.0:
			return str(key)
	return str(ordered_keys[ordered_keys.size() - 1]) if not ordered_keys.is_empty() else "drop"


static func _weighted_pick(events: Array[Dictionary], rng: RandomNumberGenerator) -> Dictionary:
	var total := 0.0
	for event_data in events:
		total += maxf(0.01, float(event_data.get("weight", 1.0)))
	var roll := rng.randf() * total
	for event_data in events:
		roll -= maxf(0.01, float(event_data.get("weight", 1.0)))
		if roll <= 0.0:
			return event_data
	return events[events.size() - 1]
