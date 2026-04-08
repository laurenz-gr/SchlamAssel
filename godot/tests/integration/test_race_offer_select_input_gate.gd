extends GutTest

const RACE_OFFER_PANEL_SCENE := preload("res://scenes/ui/race_offer_select_panel.tscn")

var _offer_confirmed_emitted: bool = false


func _sample_offer() -> Dictionary:
	return {
		"track_path": "res://data/tracks/feuchtes_moosoval.tres",
		"risk": "balanced",
		"type": "race",
	}


func test_race_offer_confirm_is_gated_for_initial_input_window() -> void:
	var panel := RACE_OFFER_PANEL_SCENE.instantiate()
	add_child_autofree(panel)

	_offer_confirmed_emitted = false
	panel.race_offer_confirmed.connect(func(_offer: Dictionary) -> void:
		_offer_confirmed_emitted = true
	)

	panel.call("present", [_sample_offer()])
	await get_tree().process_frame

	var list := panel.get_node("Margin/VBox/List") as ItemList
	var confirm := panel.get_node("Margin/VBox/Confirm") as Button
	assert_true(confirm.disabled)
	assert_true(list.has_focus())

	panel.call("_on_activate", 0)
	assert_false(_offer_confirmed_emitted)

	await get_tree().create_timer(0.2).timeout
	assert_false(confirm.disabled)

	panel.call("_on_activate", 0)
	assert_true(_offer_confirmed_emitted)
