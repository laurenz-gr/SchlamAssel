extends SceneTree

const RUN_STATE_PATH := "res://scripts/managers/run_state.gd"

const ASSEL_PATHS: Array[String] = [
	"res://data/assels/moosblitz.tres",
	"res://data/assels/kork_karl.tres",
	"res://data/assels/kies_kaethe.tres",
	"res://data/assels/kugelmax.tres",
	"res://data/assels/schwarm_susi.tres",
	"res://data/assels/troepfel_toni.tres",
]

const TRACK_MOOS := "res://data/tracks/feuchtes_moosoval.tres"
const TRACK_KORK := "res://data/tracks/korkspirale.tres"
const TRACK_KIES := "res://data/tracks/kiesrinne.tres"
const TRACK_KARTON := "res://data/tracks/schuhkarton_sprint.tres"
const TRACK_LAMPE := "res://data/tracks/lampenbahn.tres"


func _initialize() -> void:
	var runs := 60
	var probe_seed := 20260405
	var args := OS.get_cmdline_user_args()
	for i in args.size():
		var a := String(args[i])
		if a.begins_with("--runs="):
			runs = maxi(1, int(a.get_slice("=", 1)))
		elif a == "--runs" and i + 1 < args.size():
			runs = maxi(1, int(args[i + 1]))
		elif a.begins_with("--seed="):
			probe_seed = int(a.get_slice("=", 1))
		elif a == "--seed" and i + 1 < args.size():
			probe_seed = int(args[i + 1])

	var assels := _load_assels()
	var telemetry = load("res://scripts/managers/telemetry_logger.gd").new()
	var master_rng := RandomNumberGenerator.new()
	master_rng.seed = probe_seed

	print("--- Balance Probe ---")
	print("Runs: %d | Seed: %d" % [runs, probe_seed])

	for run_i in runs:
		telemetry.start_run()
		var run_state := _new_run_state()
		run_state.call("start_new_run")
		var rrng: RandomNumberGenerator = run_state.get("rng")
		rrng.seed = master_rng.randi()

		while int(run_state.get("current_race_index")) < int(run_state.get("RACES_PER_RUN")) and int(run_state.get("budget")) > 0:
			var race_idx := int(run_state.get("current_race_index"))
			var track := _pick_track_for_race(race_idx, rrng)
			run_state.set("selected_track", track)

			var win_p := OddsCalculator.win_probabilities(assels, track, run_state, rrng)
			var place_p := OddsCalculator.place_probabilities_from_win(win_p)
			var favorite_idx := _argmax(win_p)
			var outsider_idx := _argmin(win_p)
			var win_target := favorite_idx if rrng.randf() < 0.65 else outsider_idx
			var place_target := _second_best(win_p, favorite_idx)

			var win_odds := OddsCalculator.decimal_odds_from_prob(win_p[win_target], bool(run_state.get("relic_bookmaker_mistake")))
			var place_odds := OddsCalculator.place_decimal_odds_from_prob(place_p[place_target], bool(run_state.get("relic_bookmaker_mistake")))

			var budget := int(run_state.get("budget"))
			# Aligniert mit BettingPanel-Defaults (5/3), begrenzt auf Budget — sonst zu milde EV im Probe.
			var win_stake := mini(5, budget)
			var place_stake := mini(3, maxi(0, budget - win_stake))
			run_state.set("win_bet_target", win_target)
			run_state.set("win_bet_stake", win_stake)
			run_state.set("place_bet_target", place_target)
			run_state.set("place_bet_stake", place_stake)
			run_state.set("cached_win_odds", win_odds)
			run_state.set("cached_place_odds", place_odds)
			run_state.set("last_win_prob", win_p[win_target])
			run_state.set("budget", budget - win_stake - place_stake)

			var sim := RaceSimulator.new()
			get_root().add_child(sim)
			var event_kinds := PackedStringArray()
			sim.event_kind_emitted.connect(func(kind: String): event_kinds.append(kind))
			sim.setup(assels, track, run_state, int(run_state.get("player_assel_index")), rrng.randi())
			var guard := 0
			while (not sim.get("_finished")) and guard < 3200:
				sim.call("_on_tick")
				guard += 1
			var progress: PackedFloat32Array = sim.get("_progress")
			var order: Array[int] = []
			for i in progress.size():
				order.append(i)
			order.sort_custom(func(a: int, b: int): return progress[a] > progress[b])
			sim.free()

			var win_hit := win_target == order[0]
			var place_hit := false
			var place_slots := 3 if order.size() >= 5 else 2
			for p_idx in mini(place_slots, order.size()):
				if place_target == order[p_idx]:
					place_hit = true
					break
			var place_payout := OddsCalculator.integer_payout_from_decimal_odds(place_stake, place_odds) if place_hit else 0
			var payout := 0
			if win_hit:
				payout += OddsCalculator.integer_payout_from_decimal_odds(win_stake, win_odds)
			payout += place_payout
			run_state.set("budget", int(run_state.get("budget")) + payout)
			run_state.call("apply_race_aftereffects", event_kinds)

			telemetry.record_race({
				"favorite_won": order[0] == favorite_idx,
				"bet_on_favorite": win_target == favorite_idx,
				"bet_on_outsider": win_p[win_target] < 0.2,
				"place_stake": place_stake,
				"place_payout": place_payout,
				"event_kinds": event_kinds,
				"race_kind": "standard",
				"extra_bet_stake": 0,
				"extra_bet_hit": false,
				"extra_bet_payout": 0,
			})

			if int(run_state.get("budget")) <= 0:
				break
			if race_idx >= int(run_state.get("RACES_PER_RUN")) - 1:
				break

			var stable_choices := ["sprint", "corners", "stamina"]
			run_state.call("apply_stable_choice", stable_choices[rrng.randi_range(0, stable_choices.size() - 1)])
			var offers := RewardGenerator.pick_shop_offers(run_state, rrng)
			if offers.size() > 0:
				run_state.call("apply_upgrade", offers[rrng.randi_range(0, offers.size() - 1)])
			run_state.call("advance_after_shop")

		var won_run := int(run_state.get("budget")) > 0 and int(run_state.get("current_race_index")) >= int(run_state.get("RACES_PER_RUN")) - 1
		telemetry.finish_run(won_run)
		run_state.free()

	var snapshot: Dictionary = telemetry.call("snapshot")
	print("Races total: %d" % int(snapshot["races_total"]))
	print("Runs total: %d | Runs won: %d" % [int(snapshot["runs_total"]), int(snapshot["runs_won"])])
	print("Favorite winrate: %.2f%%" % (float(snapshot["favorite_winrate"]) * 100.0))
	print("Place ROI: %.3f" % float(snapshot["place_roi"]))
	print("Bets on favorite: %d | Bets on outsider: %d" % [int(snapshot["bets_on_favorite"]), int(snapshot["bets_on_outsider"])])
	var combos: Array[String] = snapshot["top_event_combos"]
	print("Top Event-Kombis pro Run: %s" % (", ".join(combos) if not combos.is_empty() else "none"))
	telemetry.call("append_snapshot_to_user_log", {"probe_runs": runs, "probe_seed": probe_seed, "probe_mode": true})
	quit(0)


func _load_assels() -> Array[AsselData]:
	var out: Array[AsselData] = []
	for p in ASSEL_PATHS:
		var res := load(p)
		if res is AsselData:
			out.append(res)
	return out


func _new_run_state() -> Node:
	var run_script: Script = load(RUN_STATE_PATH)
	return run_script.new()


func _pick_track_for_race(race_index: int, rng: RandomNumberGenerator) -> TrackData:
	match race_index:
		0:
			return load(TRACK_MOOS) as TrackData
		1:
			var mid: Array[String] = [TRACK_KORK, TRACK_KIES, TRACK_KARTON]
			return load(mid[rng.randi_range(0, mid.size() - 1)]) as TrackData
		_:
			return load(TRACK_LAMPE) as TrackData


func _argmax(arr: PackedFloat32Array) -> int:
	var idx := 0
	for i in arr.size():
		if arr[i] > arr[idx]:
			idx = i
	return idx


func _argmin(arr: PackedFloat32Array) -> int:
	var idx := 0
	for i in arr.size():
		if arr[i] < arr[idx]:
			idx = i
	return idx


func _second_best(arr: PackedFloat32Array, best_idx: int) -> int:
	var idx := 0 if best_idx != 0 else 1
	for i in arr.size():
		if i == best_idx:
			continue
		if arr[i] > arr[idx]:
			idx = i
	return idx
