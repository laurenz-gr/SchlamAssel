extends GutTest

const RACE_SCENE := preload("res://scenes/race/race_scene.tscn")


func _assels() -> Array[AsselData]:
	return [
		load("res://data/assels/moosblitz.tres") as AsselData,
		load("res://data/assels/kugelmax.tres") as AsselData,
	]


func test_race_scene_emits_player_rank_only_when_it_changes() -> void:
	RunState.start_new_run()
	var scene := RACE_SCENE.instantiate() as Control
	add_child_autofree(scene)
	scene.size = Vector2(920, 320)
	scene.call("prepare", _assels(), load("res://data/tracks/feuchtes_moosoval.tres"), RunState, 0, 19)

	var seen: Array[int] = []
	scene.player_rank_updated.connect(func(rank_human: int) -> void:
		seen.append(rank_human)
	)

	scene.call("_on_positions", PackedFloat32Array([0.2, 0.6]), PackedStringArray(["A", "B"]))
	scene.call("_on_positions", PackedFloat32Array([0.25, 0.65]), PackedStringArray(["A", "B"]))
	scene.call("_on_positions", PackedFloat32Array([0.8, 0.7]), PackedStringArray(["A", "B"]))
	scene.call("_on_positions", PackedFloat32Array([0.82, 0.71]), PackedStringArray(["A", "B"]))

	assert_eq(seen, [2, 1])


func test_rank_significance_filters_minor_churn() -> void:
	assert_false(RacePresentation.is_notable_rank_change(5, 4))
	assert_true(RacePresentation.is_notable_rank_change(4, 3))
	assert_true(RacePresentation.is_notable_rank_change(3, 5))
	assert_true(RacePresentation.is_notable_rank_change(5, 2))
	assert_true(RacePresentation.is_notable_rank_change(2, 1))
