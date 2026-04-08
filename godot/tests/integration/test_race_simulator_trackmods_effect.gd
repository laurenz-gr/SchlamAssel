extends GutTest

const Builder = preload("res://tests/helpers/test_builder.gd")


func test_wet_pockets_can_raise_temp_boost_for_moisture_assel() -> void:
	var assels := Builder.assels_default()
	var track := Builder.track_moss()
	var run_state = Builder.run_state_default()
	run_state.set_active_track_context(PackedStringArray(["trackmod.wet_pockets"]), PackedStringArray())
	var sim := RaceSimulator.new()
	add_child_autofree(sim)
	sim.setup(assels, track, run_state, 0, 777)
	sim.start_race()
	var saw := false
	for _i in 800:
		if sim.get("_finished"):
			break
		sim._on_tick()
		var tb: PackedFloat32Array = sim.get("_temp_boost")
		for j in tb.size():
			if tb[j] > 0.0001:
				saw = true
				break
		if saw:
			break
	assert_true(saw, "wet_pockets should sometimes grant temp boost on moisture-friendly field")
	run_state.queue_free()
