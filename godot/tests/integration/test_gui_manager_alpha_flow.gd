extends GutTest

const GUI_MANAGER_SCENE := preload("res://ui/gui_manager.tscn")

var _profile_stats_backup: Dictionary = {}
var _profile_unlocks_backup: Dictionary = {}
var _meta_wallet_backup: Dictionary = {}
var _meta_unlock_state_backup: Dictionary = {}
var _last_reward_backup: Dictionary = {}
var _run_history_backup: Array[Dictionary] = []


func before_each() -> void:
	_backup_game_state()
	get_tree().paused = false
	RunState.clear_resume_snapshot()


func after_each() -> void:
	get_tree().paused = false
	RunState.clear_resume_snapshot()
	_restore_game_state()


func test_alpha_pause_discard_clears_resume_and_returns_to_main_menu() -> void:
	var root := _new_gui_root()
	root.call("_start_new_run_flow")
	assert_eq(_current_screen(root), &"race_offer_select")
	assert_true(RunState.has_resume_snapshot())

	root.call("_open_pause_menu")
	assert_true(get_tree().paused)
	assert_true(_overlay_visible(root, &"pause"))

	root.call("_on_pause_quit_to_menu")
	assert_true(_overlay_visible(root, &"confirm"))

	root.call("_on_confirm_confirmed")
	assert_false(get_tree().paused)
	assert_eq(_current_screen(root), &"main_menu")
	assert_false(_overlay_visible(root, &"pause"))
	assert_false(_overlay_visible(root, &"confirm"))
	assert_false(RunState.has_resume_snapshot(), "Discarding from pause must remove the continue point.")
	assert_true(_continue_button(root).disabled, "Main menu Continue must be disabled after discarded run.")


func test_alpha_pause_settings_returns_to_run_and_reopens_pause() -> void:
	var root := _new_gui_root()
	root.call("_start_new_run_flow")
	root.call("_open_pause_menu")
	assert_true(get_tree().paused)

	root.call("_on_pause_settings")
	assert_false(get_tree().paused)
	assert_eq(_current_screen(root), &"settings")
	assert_false(_overlay_visible(root, &"pause"))

	root.call("_on_settings_closed")
	assert_eq(_current_screen(root), &"race_offer_select")
	assert_true(get_tree().paused)
	assert_true(_overlay_visible(root, &"pause"))

	root.call("_on_pause_resume")
	assert_false(get_tree().paused)
	assert_false(_overlay_visible(root, &"pause"))


func test_alpha_run_can_finish_into_meta_and_return_to_main_menu() -> void:
	var root := _new_gui_root()
	_prepare_run_at_result_screen(root)
	RunState.current_race_index = RunState.RACES_PER_RUN - 1

	root.call("_on_result_continue")
	assert_eq(_current_screen(root), &"end_run")
	assert_false(RunState.has_resume_snapshot())

	var end_footer := _end_run_footer(root)
	assert_eq(end_footer.primary_button().text, tr("UI_ACTION_META"))
	end_footer.primary_button().pressed.emit()
	assert_eq(_current_screen(root), &"meta")

	var meta_footer := _meta_footer(root)
	meta_footer.primary_button().pressed.emit()
	assert_eq(_current_screen(root), &"main_menu")


func test_alpha_end_run_secondary_action_returns_directly_to_main_menu() -> void:
	var root := _new_gui_root()
	_prepare_run_at_result_screen(root)
	RunState.current_race_index = RunState.RACES_PER_RUN - 1

	root.call("_on_result_continue")
	assert_eq(_current_screen(root), &"end_run")

	var end_footer := _end_run_footer(root)
	assert_true(end_footer.secondary_button().visible, "EndRun needs a direct main-menu exit for alpha completion.")
	assert_eq(end_footer.secondary_button().text, tr("UI_ACTION_MAIN_MENU"))
	end_footer.secondary_button().pressed.emit()
	assert_eq(_current_screen(root), &"main_menu")


func _new_gui_root() -> UiGuiManager:
	var root := GUI_MANAGER_SCENE.instantiate() as UiGuiManager
	add_child_autofree(root)
	(root.get_node("UiTransitionManager") as UiTransitionManager).enabled = false
	return root


func _prepare_run_at_result_screen(root: UiGuiManager) -> void:
	root.call("_start_new_run_flow")
	var offers: Array = RunState.race_offers
	assert_false(offers.is_empty())
	root.call("_on_race_offer_confirmed", offers[0])
	root.call("_on_pre_race_start", {})
	var order: Array[int] = [0, 1, 2, 3, 4, 5]
	root.call("_on_race_completed", order)
	assert_eq(_current_screen(root), &"result")
	assert_false(RunState.last_result_payload.is_empty())


func _current_screen(root: UiGuiManager) -> StringName:
	return root.get_node("UiRouter").call("current_screen") as StringName


func _overlay_visible(root: UiGuiManager, overlay_id: StringName) -> bool:
	return bool(root.get_node("UiRouter").call("is_overlay_visible", overlay_id))


func _continue_button(root: UiGuiManager) -> Button:
	return root.get_node("UiScaleRoot/ScreenLayer/MainMenuScreen/SafeArea/Layout/Actions/ContinueButton") as Button


func _end_run_footer(root: UiGuiManager) -> UiFooterActionBar:
	return root.get_node("UiScaleRoot/ScreenLayer/EndRunScreen/SafeArea/Layout/Footer/FooterActionBar") as UiFooterActionBar


func _meta_footer(root: UiGuiManager) -> UiFooterActionBar:
	return root.get_node("UiScaleRoot/ScreenLayer/MetaScreen/SafeArea/Layout/Footer/FooterActionBar") as UiFooterActionBar


func _backup_game_state() -> void:
	_profile_stats_backup = GameState.profile_stats.duplicate(true)
	_profile_unlocks_backup = GameState.profile_unlocks.duplicate(true)
	_meta_wallet_backup = GameState.meta_wallet.duplicate(true)
	_meta_unlock_state_backup = GameState.meta_unlock_state.duplicate(true)
	_last_reward_backup = GameState.last_run_reward_breakdown.duplicate(true)
	_run_history_backup.clear()
	for entry in GameState.run_history:
		_run_history_backup.append(entry.duplicate(true))


func _restore_game_state() -> void:
	GameState.profile_stats = _profile_stats_backup.duplicate(true)
	GameState.profile_unlocks = _profile_unlocks_backup.duplicate(true)
	GameState.meta_wallet = _meta_wallet_backup.duplicate(true)
	GameState.meta_unlock_state = _meta_unlock_state_backup.duplicate(true)
	GameState.last_run_reward_breakdown = _last_reward_backup.duplicate(true)
	GameState.run_history.clear()
	for entry in _run_history_backup:
		GameState.run_history.append(entry.duplicate(true))
