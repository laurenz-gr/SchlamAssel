extends GutTest

const RACE_SCENE := preload("res://scenes/race/race_scene.tscn")


func _assels() -> Array[AsselData]:
	return [
		load("res://data/assels/moosblitz.tres") as AsselData,
		load("res://data/assels/kugelmax.tres") as AsselData,
	]


func test_event_callout_tracks_relevant_lane_instead_of_staying_static() -> void:
	RunState.start_new_run()
	var scene := RACE_SCENE.instantiate() as Control
	add_child_autofree(scene)
	scene.size = Vector2(920, 320)
	scene.call("prepare", _assels(), load("res://data/tracks/feuchtes_moosoval.tres"), RunState, 0, 17)
	scene.call("_on_positions", PackedFloat32Array([0.28, 0.62]), PackedStringArray(["A", "B"]))

	scene.call("_on_event_kind", "food")
	var callout := scene.get_node("TrackPan/EventCallout") as Control
	var icon := scene.get_node("TrackPan/EventCallout/Margin/Row/Icon") as TextureRect
	var label := scene.get_node("TrackPan/EventCallout/Margin/Row/Label") as Label
	assert_true(callout.visible)
	assert_true(icon.visible)
	assert_not_null(icon.texture)
	assert_false(label.visible)
	var food_y := callout.position.y

	scene.call("_on_event_kind", "drop")
	assert_true(callout.visible)
	assert_true(icon.visible)
	assert_not_null(icon.texture)
	assert_false(label.visible)
	var drop_y := callout.position.y

	assert_true(absf(drop_y - food_y) > 20.0)
