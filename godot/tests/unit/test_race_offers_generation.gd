extends GutTest

const RUN_STATE_SCRIPT := preload("res://scripts/managers/run_state.gd")


func test_generates_three_or_four_offers_with_tracks_and_core_risks() -> void:
	var run_state = RUN_STATE_SCRIPT.new()
	add_child_autofree(run_state)
	run_state.rng.seed = 202601
	run_state.current_race_index = 0
	run_state.call("_generate_race_offers")
	var offers: Array = run_state.race_offers
	assert_true(offers.size() >= 3 and offers.size() <= 4)
	var risks: Dictionary = {}
	for n_variant in offers:
		var n: Dictionary = n_variant
		risks[str(n.get("risk", ""))] = true
		assert_false(str(n.get("track_path", "")).is_empty())
	assert_true(risks.has("safe"))
	assert_true(risks.has("balanced"))
	assert_true(risks.has("risky"))


func test_same_rng_seed_yields_identical_offer_seeds() -> void:
	var run_state = RUN_STATE_SCRIPT.new()
	add_child_autofree(run_state)
	run_state.rng.seed = 9001
	run_state.current_race_index = 1
	run_state.call("_generate_race_offers")
	var a: Array = run_state.race_offers.duplicate(true)
	run_state.race_offers.clear()
	run_state.rng.seed = 9001
	run_state.current_race_index = 1
	run_state.call("_generate_race_offers")
	var b: Array = run_state.race_offers
	assert_eq(a.size(), b.size())
	for i in a.size():
		assert_eq(int(a[i].get("seed", -1)), int(b[i].get("seed", -2)))
