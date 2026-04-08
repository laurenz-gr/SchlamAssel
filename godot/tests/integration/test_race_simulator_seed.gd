extends GutTest

# Covers: RS-001

const Builder = preload("res://tests/helpers/test_builder.gd")


func _simulate(race_seed: int) -> Array[int]:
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
	var idxs: Array[int] = []
	for i in progress.size():
		idxs.append(i)
	idxs.sort_custom(func(a: int, b: int): return progress[a] > progress[b])
	run_state.queue_free()
	return idxs


func test_same_seed_produces_same_placement() -> void:
	var a := _simulate(98765)
	var b := _simulate(98765)
	assert_eq(a, b)
