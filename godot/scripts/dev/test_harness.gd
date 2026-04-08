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

var _fails: int = 0
var _checks: int = 0


func _initialize() -> void:
	print("--- SchlamAssel Godot Test Harness ---")
	_test_probability_invariants()
	_test_place_slots_rule()
	_test_deterministic_race_seed()
	_test_e2e_three_race_run()

	if _fails == 0:
		print("OK: %d checks passed." % _checks)
		quit(0)
	else:
		push_error("FAIL: %d/%d checks failed." % [_fails, _checks])
		quit(1)


func _assert_true(cond: bool, label: String) -> void:
	_checks += 1
	if cond:
		print("PASS - %s" % label)
	else:
		_fails += 1
		push_error("FAIL - %s" % label)


func _assert_close(a: float, b: float, eps: float, label: String) -> void:
	_assert_true(absf(a - b) <= eps, "%s (|%.6f-%.6f|<=%.6f)" % [label, a, b, eps])


func _load_assels() -> Array[AsselData]:
	var out: Array[AsselData] = []
	for p in ASSEL_PATHS:
		var r := load(p)
		if r is AsselData:
			out.append(r)
	return out


func _new_run_state() -> Node:
	var run_script: Script = load(RUN_STATE_PATH)
	var run_state: Node = run_script.new()
	return run_state


func _pick_track_for_race(race_index: int, rng: RandomNumberGenerator) -> TrackData:
	match race_index:
		0:
			return load(TRACK_MOOS) as TrackData
		1:
			var mid: Array[String] = [TRACK_KORK, TRACK_KIES, TRACK_KARTON]
			return load(mid[rng.randi_range(0, mid.size() - 1)]) as TrackData
		_:
			return load(TRACK_LAMPE) as TrackData


func _test_probability_invariants() -> void:
	var assels := _load_assels()
	var track := load(TRACK_MOOS) as TrackData
	var run_state := _new_run_state()
	run_state.call("start_new_run")
	var rng: RandomNumberGenerator = run_state.get("rng")
	rng.seed = 1337

	var win_p := OddsCalculator.win_probabilities(assels, track, run_state, rng)
	var sum := 0.0
	for p in win_p:
		sum += p
	_assert_close(sum, 1.0, 0.0001, "Win probabilities sum to 1")

	var moos_idx := 0
	var kies_idx := 2
	_assert_true(win_p[moos_idx] != win_p[kies_idx], "Different racers get distinct win probabilities")
	run_state.free()


func _place_slots(count: int) -> int:
	return 3 if count >= 5 else 2


func _test_place_slots_rule() -> void:
	_assert_true(_place_slots(4) == 2, "Place slots: 4 runners => Top 2")
	_assert_true(_place_slots(5) == 3, "Place slots: 5 runners => Top 3")
	_assert_true(_place_slots(6) == 3, "Place slots: 6 runners => Top 3")


func _simulate_order_with_seed(race_seed: int, assels: Array[AsselData], track: TrackData, run_state: Node) -> Array[int]:
	var sim := RaceSimulator.new()
	get_root().add_child(sim)
	sim.setup(assels, track, run_state, 0, race_seed)
	var guard := 0
	while (not sim.get("_finished")) and guard < 3000:
		sim.call("_on_tick")
		guard += 1
	var order: Array[int] = []
	var idxs: Array[int] = []
	var progress: PackedFloat32Array = sim.get("_progress")
	for i in progress.size():
		idxs.append(i)
	idxs.sort_custom(func(a: int, b: int): return progress[a] > progress[b])
	order = idxs
	sim.free()
	return order


func _test_deterministic_race_seed() -> void:
	var assels := _load_assels()
	var track := load(TRACK_KIES) as TrackData
	var run_state := _new_run_state()
	run_state.call("start_new_run")
	var order_a := _simulate_order_with_seed(98765, assels, track, run_state)
	var order_b := _simulate_order_with_seed(98765, assels, track, run_state)
	_assert_true(order_a == order_b, "Same seed yields same race order")
	run_state.free()


func _test_e2e_three_race_run() -> void:
	var assels := _load_assels()
	var run_state := _new_run_state()
	run_state.call("start_new_run")
	var rng: RandomNumberGenerator = run_state.get("rng")
	rng.seed = 20260405

	var completed_races := 0
	var last_budget: int = run_state.get("budget")
	var total_events := 0
	for race_idx in 3:
		var track := _pick_track_for_race(race_idx, rng)
		run_state.set("selected_track", track)

		var win_p := OddsCalculator.win_probabilities(assels, track, run_state, rng)
		var place_p := OddsCalculator.place_probabilities_from_win(win_p)
		var win_odds := PackedFloat32Array()
		var place_odds := PackedFloat32Array()

		var best_idx := 0
		for i in win_p.size():
			if win_p[i] > win_p[best_idx]:
				best_idx = i
			win_odds.append(OddsCalculator.decimal_odds_from_prob(win_p[i], bool(run_state.get("relic_bookmaker_mistake"))))
			place_odds.append(OddsCalculator.place_decimal_odds_from_prob(place_p[i], bool(run_state.get("relic_bookmaker_mistake"))))

		var second_idx := 0
		for j in win_p.size():
			if j == best_idx:
				continue
			if second_idx == best_idx or win_p[j] > win_p[second_idx]:
				second_idx = j

		var budget: int = run_state.get("budget")
		var win_stake := mini(2, budget)
		var place_stake := mini(1, maxi(0, budget - win_stake))

		run_state.set("win_bet_target", best_idx)
		run_state.set("win_bet_stake", win_stake)
		run_state.set("place_bet_target", second_idx)
		run_state.set("place_bet_stake", place_stake)
		run_state.set("cached_win_odds", win_odds[best_idx])
		run_state.set("cached_place_odds", place_odds[second_idx])
		run_state.set("budget", budget - win_stake - place_stake)

		var sim := RaceSimulator.new()
		get_root().add_child(sim)
		var race_events := PackedStringArray()
		sim.announcement.connect(func(t: String): race_events.append(t))
		sim.setup(assels, track, run_state, 0, 40400 + race_idx)
		var guard := 0
		while (not sim.get("_finished")) and guard < 3000:
			sim.call("_on_tick")
			guard += 1

		var progress: PackedFloat32Array = sim.get("_progress")
		var order: Array[int] = []
		for i in progress.size():
			order.append(i)
		order.sort_custom(func(a: int, b: int): return progress[a] > progress[b])
		sim.free()

		_assert_true(order.size() == assels.size(), "E2E race %d produced full placement order" % (race_idx + 1))
		run_state.set("last_race_placements", order)
		run_state.set("last_race_event_log", race_events)
		total_events += race_events.size()

		var winner_hit := int(run_state.get("win_bet_target")) == order[0]
		var place_hit := false
		var place_slots := _place_slots(order.size())
		for p_idx in mini(place_slots, order.size()):
			if int(run_state.get("place_bet_target")) == order[p_idx]:
				place_hit = true
				break
		var payout := 0
		if winner_hit:
			payout += OddsCalculator.integer_payout_from_decimal_odds(int(run_state.get("win_bet_stake")), float(run_state.get("cached_win_odds")))
		if place_hit:
			payout += OddsCalculator.integer_payout_from_decimal_odds(int(run_state.get("place_bet_stake")), float(run_state.get("cached_place_odds")))
		run_state.set("budget", int(run_state.get("budget")) + payout)
		_assert_true(int(run_state.get("budget")) >= 0, "E2E race %d keeps non-negative budget" % (race_idx + 1))

		completed_races += 1
		if race_idx < 2:
			var before_summary: String = run_state.call("player_training_summary")
			run_state.call("apply_stable_choice", "stamina" if race_idx == 0 else "corners")
			var after_summary: String = run_state.call("player_training_summary")
			_assert_true(before_summary != after_summary, "Stable choice after race %d updates training" % (race_idx + 1))
			var offers := RewardGenerator.pick_shop_offers(run_state, rng)
			_assert_true(offers.size() == 3, "Shop after race %d offers 3 choices" % (race_idx + 1))
			run_state.call("apply_upgrade", offers[0])
			run_state.call("advance_after_shop")
		last_budget = int(run_state.get("budget"))

	_assert_true(completed_races == 3, "E2E run completed three races")
	_assert_true(total_events > 0, "E2E run generated at least one race event")
	_assert_true(last_budget >= 0, "E2E run ended with valid budget state")
	run_state.free()
