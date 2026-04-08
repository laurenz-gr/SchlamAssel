extends RefCounted
class_name TelemetryLogger

var runs_total: int = 0
var runs_won: int = 0
var races_total: int = 0

var favorite_wins: int = 0
var bets_on_favorite: int = 0
var bets_on_outsider: int = 0

var place_stake_total: float = 0.0
var place_payout_total: float = 0.0

var extra_bet_stake_total: int = 0
var extra_bet_payout_total: int = 0
var extra_bet_hits: int = 0
var extra_bet_count: int = 0

var race_kind_counts: Dictionary = {}

var _current_run_event_seen: Dictionary = {}
var event_combo_counts: Dictionary = {}


func start_run() -> void:
	_current_run_event_seen.clear()
	race_kind_counts.clear()
	extra_bet_stake_total = 0
	extra_bet_payout_total = 0
	extra_bet_hits = 0
	extra_bet_count = 0


func record_race(args: Dictionary) -> void:
	races_total += 1
	if bool(args.get("favorite_won", false)):
		favorite_wins += 1
	if bool(args.get("bet_on_favorite", false)):
		bets_on_favorite += 1
	if bool(args.get("bet_on_outsider", false)):
		bets_on_outsider += 1
	place_stake_total += float(args.get("place_stake", 0.0))
	place_payout_total += float(args.get("place_payout", 0.0))

	var rk := str(args.get("race_kind", "standard"))
	race_kind_counts[rk] = int(race_kind_counts.get(rk, 0)) + 1

	var xstake := int(args.get("extra_bet_stake", 0))
	if xstake > 0:
		extra_bet_count += 1
		extra_bet_stake_total += xstake
		if bool(args.get("extra_bet_hit", false)):
			extra_bet_hits += 1
		extra_bet_payout_total += int(args.get("extra_bet_payout", 0))

	var kinds: PackedStringArray = args.get("event_kinds", PackedStringArray())
	for k in kinds:
		_current_run_event_seen[k] = true


func finish_run(won: bool) -> void:
	runs_total += 1
	if won:
		runs_won += 1
	var combo := _run_combo_key()
	event_combo_counts[combo] = int(event_combo_counts.get(combo, 0)) + 1


func _run_combo_key() -> String:
	if _current_run_event_seen.is_empty():
		return "none"
	var keys := _current_run_event_seen.keys()
	keys.sort()
	var out: Array[String] = []
	for k in keys:
		out.append(str(k))
	return "+".join(out)


func favorite_winrate() -> float:
	if races_total <= 0:
		return 0.0
	return float(favorite_wins) / float(races_total)


func place_roi() -> float:
	if place_stake_total <= 0.0:
		return 0.0
	return place_payout_total / place_stake_total


func top_event_combos(limit: int = 3) -> Array[String]:
	var pairs: Array[Dictionary] = []
	for k in event_combo_counts.keys():
		pairs.append({"combo": str(k), "count": int(event_combo_counts[k])})
	pairs.sort_custom(func(a: Dictionary, b: Dictionary): return int(a["count"]) > int(b["count"]))
	var out: Array[String] = []
	for i in mini(limit, pairs.size()):
		var p := pairs[i]
		out.append("%s (%d)" % [p["combo"], p["count"]])
	return out


func extra_bet_hit_rate() -> float:
	if extra_bet_count <= 0:
		return 0.0
	return float(extra_bet_hits) / float(extra_bet_count)


func race_kind_breakdown() -> String:
	var keys: Array = race_kind_counts.keys()
	keys.sort()
	var parts: Array[String] = []
	for k in keys:
		parts.append("%s:%d" % [str(k), int(race_kind_counts[k])])
	return ",".join(parts) if not parts.is_empty() else "none"


func brief_summary() -> String:
	var fav := favorite_winrate() * 100.0
	var roi := place_roi()
	var combos := top_event_combos(1)
	var top := combos[0] if not combos.is_empty() else "none"
	var xhit := extra_bet_hit_rate() * 100.0
	var rk := race_kind_breakdown()
	return "FavWin %.1f%% | PlaceROI %.2f | TopCombo %s | XBetHit %.0f%% | Races{%s}" % [fav, roi, top, xhit, rk]


func snapshot() -> Dictionary:
	return {
		"runs_total": runs_total,
		"runs_won": runs_won,
		"races_total": races_total,
		"favorite_winrate": favorite_winrate(),
		"bets_on_favorite": bets_on_favorite,
		"bets_on_outsider": bets_on_outsider,
		"place_stake_total": place_stake_total,
		"place_payout_total": place_payout_total,
		"place_roi": place_roi(),
		"top_event_combos": top_event_combos(3),
		"race_kind_counts": race_kind_counts.duplicate(true),
		"extra_bet_stake_total": extra_bet_stake_total,
		"extra_bet_payout_total": extra_bet_payout_total,
		"extra_bet_hit_rate": extra_bet_hit_rate(),
	}


func append_snapshot_to_user_log(extra: Dictionary = {}) -> void:
	var payload := snapshot()
	for k in extra.keys():
		payload[k] = extra[k]
	var line := JSON.stringify(payload)
	var path := "user://telemetry_runs.jsonl"
	var f := FileAccess.open(path, FileAccess.READ_WRITE)
	if f == null:
		f = FileAccess.open(path, FileAccess.WRITE)
		if f == null:
			return
	f.seek_end()
	f.store_line(line)
	f.close()


## Pro Rennen: Budget, Payout, Platzierungs-Favorit — siehe docs/balance_debug_telemetry.md
func append_race_jsonl(race: Dictionary) -> void:
	var path := "user://telemetry_races.jsonl"
	var f := FileAccess.open(path, FileAccess.READ_WRITE)
	if f == null:
		f = FileAccess.open(path, FileAccess.WRITE)
		if f == null:
			return
	f.seek_end()
	f.store_line(JSON.stringify(race))
	f.close()
