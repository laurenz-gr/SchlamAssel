extends GutTest

const Builder = preload("res://tests/helpers/test_builder.gd")


func test_mid_race_events_are_throttled_even_on_high_event_tracks() -> void:
	var assels := Builder.assels_default()
	var track := Builder.track_moss().duplicate(true) as TrackData
	track.event_chance = 0.7
	track.temperature = 0.8
	track.hazards = 3
	var run_state := Builder.run_state_default()
	var sim := RaceSimulator.new()
	add_child_autofree(sim)
	sim.setup(assels, track, run_state, 0, 424242)

	var guard := 0
	while (not sim.get("_finished")) and guard < 4000:
		sim.call("_on_tick")
		guard += 1

	assert_true(sim.get("_finished"), "Race should finish within guard ticks.")
	var event_count := int(sim.call("mid_event_trigger_count"))
	assert_true(event_count > 0, "High-event track should still trigger events.")
	assert_true(event_count <= 12, "Event pacing should stay readable even on volatile tracks.")

	run_state.queue_free()
