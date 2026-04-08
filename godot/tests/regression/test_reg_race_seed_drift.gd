extends GutTest

# Regression ID: REG-RACE-SEED-DRIFT
# Covers: RS-001

const Builder = preload("res://tests/helpers/test_builder.gd")


func test_same_seed_keeps_identical_race_order() -> void:
	var first := _simulate_order(777777)
	var second := _simulate_order(777777)
	assert_eq(first, second, "Race order drifted for identical seed.")


func _simulate_order(race_seed: int) -> Array[int]:
	var assels := Builder.assels_default()
	var track := load("res://data/tracks/kiesrinne.tres") as TrackData
	var run_state := Builder.run_state_default()
	var sim := RaceSimulator.new()
	add_child_autofree(sim)
	sim.setup(assels, track, run_state, 0, race_seed)

	var guard := 0
	while (not sim.get("_finished")) and guard < 3000:
		sim.call("_on_tick")
		guard += 1

	var progress: PackedFloat32Array = sim.get("_progress")
	var order: Array[int] = []
	for i in range(progress.size()):
		order.append(i)
	order.sort_custom(func(a: int, b: int): return progress[a] > progress[b])
	run_state.queue_free()
	return order
