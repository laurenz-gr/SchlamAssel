extends GutTest

# Covers: RF-001, RF-002, RF-003, RF-004

const RUN_STATE_SCRIPT := preload("res://scripts/managers/run_state.gd")


func _cleanup_resume_snapshot() -> void:
	var path := ProjectSettings.globalize_path(RUN_STATE_SCRIPT.ACTIVE_RUN_PATH)
	if FileAccess.file_exists(RUN_STATE_SCRIPT.ACTIVE_RUN_PATH):
		DirAccess.remove_absolute(path)


func test_start_new_run_resets_budget_bets_and_modifiers() -> void:
	_cleanup_resume_snapshot()
	var run_state: Node = RUN_STATE_SCRIPT.new()
	add_child_autofree(run_state)

	run_state.set("budget", 1)
	run_state.set("win_bet_target", 2)
	run_state.set("win_bet_stake", 5)
	run_state.set("place_bet_target", 1)
	run_state.set("place_bet_stake", 4)
	run_state.set("moisture_fit_bonus", 0.9)
	run_state.set("player_training_speed", 2.2)
	run_state.set("event_speed_mod", 0.4)
	run_state.set("relic_fog_sprayer", true)

	run_state.call("start_new_run")

	assert_eq(run_state.get("budget"), RUN_STATE_SCRIPT.START_BUDGET)
	assert_eq(run_state.get("current_race_index"), 0)
	assert_eq(run_state.get("win_bet_target"), -1)
	assert_eq(run_state.get("win_bet_stake"), 0)
	assert_eq(run_state.get("place_bet_target"), -1)
	assert_eq(run_state.get("place_bet_stake"), 0)
	assert_eq(run_state.get("moisture_fit_bonus"), 0.0)
	assert_eq(run_state.get("player_training_speed"), 0.0)
	assert_eq(run_state.get("event_speed_mod"), 0.0)
	assert_false(run_state.get("relic_fog_sprayer"))
	_cleanup_resume_snapshot()


func test_advance_after_shop_increments_races_and_finishes_run_after_three() -> void:
	_cleanup_resume_snapshot()
	var run_state: Node = RUN_STATE_SCRIPT.new()
	add_child_autofree(run_state)
	run_state.call("start_new_run")

	run_state.call("advance_after_shop")
	assert_eq(run_state.get("current_race_index"), 1)
	assert_false(run_state.call("is_run_finished"))

	run_state.call("advance_after_shop")
	assert_eq(run_state.get("current_race_index"), 2)
	assert_false(run_state.call("is_run_finished"))

	run_state.call("advance_after_shop")
	assert_eq(run_state.get("current_race_index"), 3)
	assert_true(run_state.call("is_run_finished"))
	_cleanup_resume_snapshot()


func test_apply_upgrade_changes_runtime_modifiers() -> void:
	_cleanup_resume_snapshot()
	var run_state: Node = RUN_STATE_SCRIPT.new()
	add_child_autofree(run_state)
	run_state.call("start_new_run")

	var moisture_upgrade := load("res://data/upgrades/moisture_fit.tres")
	assert_not_null(moisture_upgrade)
	run_state.call("apply_upgrade", moisture_upgrade)
	assert_true(run_state.get("moisture_fit_bonus") > 0.0)

	var relic_upgrade := load("res://data/upgrades/relic_fog.tres")
	assert_not_null(relic_upgrade)
	run_state.call("apply_upgrade", relic_upgrade)
	assert_true(run_state.get("relic_fog_sprayer"))
	_cleanup_resume_snapshot()


func test_next_race_budget_bonus_is_applied_once() -> void:
	_cleanup_resume_snapshot()
	var run_state: Node = RUN_STATE_SCRIPT.new()
	add_child_autofree(run_state)
	run_state.call("start_new_run")

	run_state.set("budget", 10)
	run_state.set("next_race_budget_bonus", 3)

	run_state.call("apply_start_of_race_budget_bonus")
	assert_eq(run_state.get("budget"), 13)
	assert_eq(run_state.get("next_race_budget_bonus"), 0)

	run_state.call("apply_start_of_race_budget_bonus")
	assert_eq(run_state.get("budget"), 13)
	_cleanup_resume_snapshot()


func test_resume_snapshot_roundtrip_restores_phase_budget_and_track() -> void:
	_cleanup_resume_snapshot()
	var run_state: Node = RUN_STATE_SCRIPT.new()
	add_child_autofree(run_state)
	run_state.call("start_new_run")

	var track := load("res://data/tracks/korkspirale.tres").duplicate(true)
	run_state.set("budget", 7)
	run_state.set("current_race_index", 1)
	run_state.set("player_assel_index", 2)
	run_state.set("selected_track", track)
	run_state.set("race_offers", [{"id": "offer_a", "risk": "balanced"}])
	run_state.set("last_result_payload", {"player_won": true, "summary_bb": "ok"})
	run_state.set("active_race_seed", 424242)
	run_state.call("save_resume_snapshot", "result")

	assert_true(run_state.call("has_resume_snapshot"))

	var restored: Node = RUN_STATE_SCRIPT.new()
	add_child_autofree(restored)
	assert_true(restored.call("has_resume_snapshot"))
	assert_eq(restored.get("resume_phase"), "result")
	assert_eq(restored.get("budget"), 7)
	assert_eq(restored.get("current_race_index"), 1)
	assert_eq(restored.get("player_assel_index"), 2)
	assert_eq(restored.get("active_race_seed"), 424242)
	assert_eq(restored.get("last_result_payload")["player_won"], true)
	assert_not_null(restored.get("selected_track"))
	assert_eq((restored.get("selected_track") as TrackData).track_name, "TRACK_CORK_SPIRAL_NAME")
	_cleanup_resume_snapshot()
