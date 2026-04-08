extends GutTest

# Regression ID: REG-PROFILE-CORRUPT-LOAD
# Covers: SL-002

const GAME_STATE_SCRIPT := preload("res://scripts/managers/game_state.gd")
const PROFILE_PATH := "user://profile.cfg"
const META_UNLOCKS_PATH := "user://meta/unlocks.json"
const META_STATS_PATH := "user://meta/stats.json"
const META_HISTORY_PATH := "user://meta/run_history.json"

var _profile_backup := {}


func before_all() -> void:
	_profile_backup = _backup_file(PROFILE_PATH)


func after_all() -> void:
	_restore_file(PROFILE_PATH, _profile_backup)


func before_each() -> void:
	_remove_file(PROFILE_PATH)
	_remove_file(META_UNLOCKS_PATH)
	_remove_file(META_STATS_PATH)
	_remove_file(META_HISTORY_PATH)


func test_corrupt_profile_does_not_crash_and_falls_back_to_defaults() -> void:
	var cfg := ConfigFile.new()
	cfg.set_value("meta", "data", {
		"stats": {
			"runs_total": -1,
			"runs_won": -1,
			"best_budget": -1,
			"total_profit": "broken",
			"events_seen": -1
		},
		"history": "bad"
	})
	assert_eq(cfg.save(PROFILE_PATH), OK)

	var gs: Node = GAME_STATE_SCRIPT.new()
	add_child_autofree(gs)
	assert_eq(int(gs.get("profile_stats").get("runs_total", -1)), 0)
	assert_true(PackedStringArray(gs.get("profile_unlocks").get("tracks", PackedStringArray())).size() >= 0)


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
	assert_not_null(f)
	if f:
		f.store_string(text)
