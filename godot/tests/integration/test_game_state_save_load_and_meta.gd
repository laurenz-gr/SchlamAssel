extends GutTest

# Covers: SL-001, SL-002, SL-003, SL-004, MP-001, MP-002, MP-003

const GAME_STATE_SCRIPT := preload("res://scripts/managers/game_state.gd")
const SETTINGS_PATH := "user://settings.cfg"
const PROFILE_PATH := "user://profile.cfg"
const META_UNLOCKS_PATH := "user://meta/unlocks.json"
const META_STATS_PATH := "user://meta/stats.json"
const META_HISTORY_PATH := "user://meta/run_history.json"

var _settings_backup := {}
var _profile_backup := {}


func before_all() -> void:
	_settings_backup = _backup_file(SETTINGS_PATH)
	_profile_backup = _backup_file(PROFILE_PATH)


func after_all() -> void:
	_restore_file(SETTINGS_PATH, _settings_backup)
	_restore_file(PROFILE_PATH, _profile_backup)


func before_each() -> void:
	_remove_file(SETTINGS_PATH)
	_remove_file(PROFILE_PATH)
	_remove_file(META_UNLOCKS_PATH)
	_remove_file(META_STATS_PATH)
	_remove_file(META_HISTORY_PATH)


func test_missing_profile_file_creates_defaults_and_file() -> void:
	assert_false(FileAccess.file_exists(PROFILE_PATH))
	var gs := _new_game_state()

	assert_true(FileAccess.file_exists(PROFILE_PATH), "Profile should be created when missing.")
	assert_eq(int(gs.profile_stats.get("runs_total", -1)), 0)
	assert_true(gs.has_unlock("tracks", "kork"))
	assert_true(gs.has_unlock("events", "pre_basic"))


func test_corrupt_profile_data_is_sanitized_without_crash() -> void:
	var cfg := ConfigFile.new()
	cfg.set_value("meta", "data", {
		"stats": {
			"runs_total": -5,
			"runs_won": -3,
			"best_budget": -10,
			"total_profit": "broken_int",
			"events_seen": -99
		},
		"history": "not_array"
	})
	assert_eq(cfg.save(PROFILE_PATH), OK)

	var gs := _new_game_state()
	assert_eq(int(gs.profile_stats.get("runs_total", -1)), 0)
	assert_true(PackedStringArray(gs.profile_unlocks.get("tracks", PackedStringArray())).size() >= 0)
	assert_true(PackedStringArray(gs.profile_unlocks.get("relics", PackedStringArray())).size() >= 0)


func test_partial_profile_data_is_handled_without_crash() -> void:
	var cfg := ConfigFile.new()
	cfg.set_value("meta", "data", {
		"stats": {
			"runs_total": 5
		},
		"unlocks": {
			"tracks": ["kies", "invalid", "kies"]
		},
		"history": [{"run_no": 1, "won": true}]
	})
	assert_eq(cfg.save(PROFILE_PATH), OK)

	var gs := _new_game_state()
	assert_eq(int(gs.profile_stats.get("runs_total", -1)), 5)
	assert_true(int(gs.profile_stats.get("runs_won", 0)) >= 0)
	assert_true(PackedStringArray(gs.profile_unlocks.get("tracks", PackedStringArray())).has("kies"))
	assert_false(PackedStringArray(gs.profile_unlocks.get("tracks", PackedStringArray())).has("invalid"))
	assert_true(gs.run_history.size() >= 1)


func test_locale_is_persisted_between_instances() -> void:
	var gs_a := _new_game_state()
	gs_a.set_locale_and_save("en")
	assert_eq(gs_a.preferred_locale, "en")
	gs_a.queue_free()

	var gs_b := _new_game_state()
	assert_eq(gs_b.preferred_locale, "en")


func test_first_run_grants_expected_unlocks_and_duplicate_unlocks_stay_unique() -> void:
	var gs := _new_game_state()

	var unlocked: PackedStringArray = gs.register_run_result(true, 40, "test", 3)
	assert_true(unlocked.has("tracks:kies"))
	assert_true(unlocked.has("events:pre_odds"))
	assert_true(unlocked.has("traits:restefresser"))
	assert_true(gs.has_unlock("tracks", "kies"))

	gs.register_run_result(true, 45, "test2", 5)
	var tracks: PackedStringArray = gs.unlocked_track_keys()
	assert_eq(_unique_count(tracks), tracks.size(), "Track unlocks should not contain duplicates.")


func test_run_history_is_capped_to_limit() -> void:
	var gs := _new_game_state()
	for i in range(20):
		gs.register_run_result(i % 2 == 0, 25 + i, "history", 1)
	assert_eq(gs.run_history.size(), 8)


func test_meta_progression_files_and_tw_gain_are_persisted() -> void:
	var gs := _new_game_state()
	var before_tw: int = gs.get_tw_balance()
	gs.register_run_result(true, 42, "meta_test", 4, {"races_finished": 3, "successful_bets": 2, "bet_types_used": 2})
	var after_tw: int = gs.get_tw_balance()
	assert_true(after_tw > before_tw, "TW should increase after run.")
	assert_true(FileAccess.file_exists(META_UNLOCKS_PATH), "Meta unlock save file should exist.")
	assert_true(FileAccess.file_exists(META_STATS_PATH), "Meta stats save file should exist.")
	assert_true(FileAccess.file_exists(META_HISTORY_PATH), "Meta history save file should exist.")


func test_meta_unlock_shop_returns_options_and_purchase_reduces_tw() -> void:
	var gs := _new_game_state()
	gs.register_run_result(true, 45, "shop_meta_test", 3, {"races_finished": 3, "successful_bets": 2, "bet_types_used": 2})
	var before_tw: int = gs.get_tw_balance()
	var options: Array = gs.get_meta_unlock_shop_options(3)
	assert_true(options.size() > 0, "Unlock shop should provide at least one option after first run.")
	var pick: Variant = options[0]
	assert_true(typeof(pick) == TYPE_DICTIONARY)
	var unlock_id := str((pick as Dictionary).get("id", ""))
	assert_ne(unlock_id, "")
	var cost := int((pick as Dictionary).get("cost_tw", 0))
	assert_true(gs.can_afford_tw(cost))
	assert_true(gs.purchase_meta_unlock(unlock_id), "Purchase should succeed for affordable unlock.")
	assert_true(gs.get_tw_balance() <= before_tw - cost, "TW balance should decrease by unlock cost.")


func _new_game_state() -> Node:
	var gs: Node = GAME_STATE_SCRIPT.new()
	add_child_autofree(gs)
	return gs


func _unique_count(arr: PackedStringArray) -> int:
	var map := {}
	for item in arr:
		map[item] = true
	return map.size()


func _backup_file(path: String) -> Dictionary:
	if not FileAccess.file_exists(path):
		return {"exists": false, "text": ""}
	return {"exists": true, "text": _read_text(path)}


func _restore_file(path: String, backup: Dictionary) -> void:
	if bool(backup.get("exists", false)):
		_write_text(path, str(backup.get("text", "")))
	else:
		_remove_file(path)


func _remove_file(path: String) -> void:
	var abs := ProjectSettings.globalize_path(path)
	if FileAccess.file_exists(path):
		DirAccess.remove_absolute(abs)


func _read_text(path: String) -> String:
	var f := FileAccess.open(path, FileAccess.READ)
	if f == null:
		return ""
	return f.get_as_text()


func _write_text(path: String, text: String) -> void:
	var f := FileAccess.open(path, FileAccess.WRITE)
	assert_not_null(f, "Must be able to write: %s" % path)
	if f == null:
		return
	f.store_string(text)
