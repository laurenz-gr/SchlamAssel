extends GutTest

# Covers: OD-001, OD-003

const Builder = preload("res://tests/helpers/test_builder.gd")
const DeterministicRng = preload("res://tests/helpers/deterministic_rng.gd")


func test_win_probabilities_sum_to_one_for_fixed_seed() -> void:
	var assels := Builder.assels_default()
	var track := Builder.track_moss()
	var run_state := Builder.run_state_default()
	var rng := DeterministicRng.with_seed(1337)

	var probs := OddsCalculator.win_probabilities(assels, track, run_state, rng)
	var sum := 0.0
	for p in probs:
		sum += p

	assert_almost_eq(sum, 1.0, 0.0001, "Win probabilities must be normalized.")
	run_state.queue_free()


func test_decimal_odds_are_clamped_to_valid_range() -> void:
	var low := OddsCalculator.decimal_odds_from_prob(-1.0, false)
	var high := OddsCalculator.decimal_odds_from_prob(99.0, false)

	assert_true(low >= 1.1)
	assert_true(high >= 1.1)


func test_compute_betting_odds_arrays_house_mult_scales_decimal_odds() -> void:
	var assels := Builder.assels_default()
	var track := Builder.track_moss()
	var run_state := Builder.run_state_default()
	var seed := 20260407
	var rng_full := DeterministicRng.with_seed(seed)
	var pack_full: Dictionary = OddsCalculator.compute_betting_odds_arrays(
		assels, track, run_state, rng_full, 1.0
	)
	var rng_scaled := DeterministicRng.with_seed(seed)
	var pack_scaled: Dictionary = OddsCalculator.compute_betting_odds_arrays(
		assels, track, run_state, rng_scaled, 0.93
	)
	var wpf: PackedFloat32Array = pack_full["win_probs"]
	var wps: PackedFloat32Array = pack_scaled["win_probs"]
	assert_eq(wpf.size(), wps.size())
	for i in wpf.size():
		assert_almost_eq(wpf[i], wps[i], 0.00001)
	var wof: PackedFloat32Array = pack_full["win_odds"]
	var wos: PackedFloat32Array = pack_scaled["win_odds"]
	for i in wof.size():
		assert_almost_eq(wos[i], wof[i] * 0.93, 0.0001)
	var pof: PackedFloat32Array = pack_full["place_odds"]
	var pos: PackedFloat32Array = pack_scaled["place_odds"]
	for i in pof.size():
		assert_almost_eq(pos[i], pof[i] * 0.93, 0.0001)
	assert_eq(int(pack_full["favorite_idx"]), int(pack_scaled["favorite_idx"]))
	run_state.queue_free()
