extends GutTest

const Builder = preload("res://tests/helpers/test_builder.gd")


func test_pick_pre_race_returns_valid_event_with_climate_hint() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 31415
	var track := Builder.track_moss()
	var ev_wet := RunEventSystem.pick_pre_race_event(track, rng, PackedStringArray(), "wet")
	assert_false(ev_wet.is_empty())
	assert_true(ev_wet.has("id"))
	rng.seed = 31415
	var ev_dry := RunEventSystem.pick_pre_race_event(track, rng, PackedStringArray(), "dry")
	assert_false(ev_dry.is_empty())
