extends GutTest

const GUI_MANAGER_SCENE := preload("res://ui/gui_manager.tscn")


func _menu_continue_button(root: Node) -> Button:
	return root.get_node("UiScaleRoot/ScreenLayer/MainMenuScreen/SafeArea/Layout/Actions/ContinueButton") as Button


func _cleanup_resume_snapshot() -> void:
	RunState.clear_resume_snapshot()


func test_gui_manager_flow_updates_resume_snapshot_across_run_phases() -> void:
	_cleanup_resume_snapshot()
	var root: Node = GUI_MANAGER_SCENE.instantiate()
	add_child_autofree(root)

	root.call("_start_new_run_flow")
	assert_eq(RunState.resume_phase, "race_offer_select")
	assert_true(RunState.has_resume_snapshot())

	var offers: Array = RunState.race_offers
	assert_false(offers.is_empty())
	root.call("_on_race_offer_confirmed", offers[0])
	assert_eq(RunState.resume_phase, "pre_race")
	assert_not_null(RunState.selected_track)

	root.call("_on_pre_race_start", {})
	assert_eq(RunState.resume_phase, "race")
	assert_true(int(RunState.active_race_seed) != 0)

	var order: Array[int] = [0, 1, 2, 3, 4, 5]
	root.call("_on_race_completed", order)
	assert_eq(RunState.resume_phase, "result")
	assert_false(RunState.last_result_payload.is_empty())

	root.call("_on_result_continue")
	assert_eq(RunState.resume_phase, "shop")
	assert_true(RunState.has_resume_snapshot())
	_cleanup_resume_snapshot()


func test_main_menu_continue_button_tracks_resume_snapshot_state() -> void:
	_cleanup_resume_snapshot()
	var root: Node = GUI_MANAGER_SCENE.instantiate()
	add_child_autofree(root)
	var continue_button := _menu_continue_button(root)

	root.get_node("UiScaleRoot/ScreenLayer/MainMenuScreen").call("present_from_state")
	assert_true(continue_button.disabled)

	root.call("_start_new_run_flow")
	root.get_node("UiScaleRoot/ScreenLayer/MainMenuScreen").call("present_from_state")
	assert_false(continue_button.disabled)

	RunState.clear_resume_snapshot()
	root.get_node("UiScaleRoot/ScreenLayer/MainMenuScreen").call("present_from_state")
	assert_true(continue_button.disabled)
