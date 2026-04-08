extends GutTest

# Covers: OD-002


func test_favorite_gets_better_decimal_odds_than_clear_underdog() -> void:
	var favorite := _make_assel(8.5, 7.5, 7.0, 7.0, 0.8, 0.9)
	var underdog := _make_assel(2.5, 2.0, 2.2, 2.0, 0.2, 0.1)
	var track := _make_track()
	var run_state := preload("res://scripts/managers/run_state.gd").new()
	run_state.call("start_new_run")

	var rng := RandomNumberGenerator.new()
	rng.seed = 424242
	var probs := OddsCalculator.win_probabilities([favorite, underdog], track, run_state, rng)
	var favorite_odds := OddsCalculator.decimal_odds_from_prob(probs[0], false)
	var underdog_odds := OddsCalculator.decimal_odds_from_prob(probs[1], false)

	assert_true(probs[0] > probs[1], "Favorite should have higher win probability.")
	assert_true(favorite_odds < underdog_odds, "Favorite should have lower decimal odds.")
	run_state.queue_free()


func _make_assel(speed: float, accel: float, stamina: float, cornering: float, moisture: float, moss_affinity: float) -> AsselData:
	var a := AsselData.new()
	a.assel_name = "TEST_ASSEL"
	a.base_speed = speed
	a.acceleration = accel
	a.stamina = stamina
	a.cornering = cornering
	a.moisture_affinity = moisture
	a.surface_affinity_moss = moss_affinity
	a.surface_affinity_bark = 0.5
	a.surface_affinity_gravel = 0.5
	a.weight = 1.0
	a.traits = []
	return a


func _make_track() -> TrackData:
	var t := TrackData.new()
	t.track_name = "TEST_TRACK"
	t.length = 100.0
	t.surface_type = TrackData.SurfaceType.MOSS
	t.humidity = 0.7
	t.temperature = 0.4
	t.turn_count = 3
	t.hazards = 1
	t.event_chance = 0.1
	return t
