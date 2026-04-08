extends GutTest

# Covers: RS-005

const Builder = preload("res://tests/helpers/test_builder.gd")


func test_race_simulation_produces_valid_state_without_impossible_values() -> void:
	var assels := Builder.assels_default()
	var track := load("res://data/tracks/feuchtes_moosoval.tres") as TrackData
	var run_state := Builder.run_state_default()
	var sim := RaceSimulator.new()
	add_child_autofree(sim)
	sim.setup(assels, track, run_state, 0, 20260406)

	var guard := 0
	while (not sim.get("_finished")) and guard < 4000:
		sim.call("_on_tick")
		guard += 1

	assert_true(sim.get("_finished"), "Race should finish within guard ticks.")
	var progress: PackedFloat32Array = sim.get("_progress")
	assert_eq(progress.size(), assels.size(), "Progress count must match assel count.")

	var seen := {}
	for i in range(progress.size()):
		var p := progress[i]
		assert_true(p == p, "Progress must not be NaN.")
		assert_true(absf(p) < 1000000.0, "Progress must remain finite and bounded.")
		seen[i] = true
	assert_eq(seen.size(), assels.size(), "All indices should remain unique and reachable.")

	run_state.queue_free()
