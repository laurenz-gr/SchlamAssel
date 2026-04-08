extends GutTest

const GAME_STATE_SCRIPT := preload("res://scripts/managers/game_state.gd")
const SETTINGS_PATH := "user://settings.cfg"

var _settings_backup := {}


func before_all() -> void:
	_settings_backup = _backup_file(SETTINGS_PATH)


func after_all() -> void:
	_restore_file(SETTINGS_PATH, _settings_backup)


func before_each() -> void:
	_remove_file(SETTINGS_PATH)


func test_master_volume_and_ui_scale_survive_new_game_state_instance() -> void:
	var gs_a: Node = GAME_STATE_SCRIPT.new()
	add_child_autofree(gs_a)
	gs_a.call("set_master_volume_linear_and_save", 0.42)
	gs_a.call("set_ui_scale_and_save", 1.15)
	gs_a.queue_free()

	var gs_b: Node = GAME_STATE_SCRIPT.new()
	add_child_autofree(gs_b)
	assert_almost_eq(float(gs_b.get("master_volume_linear")), 0.42, 0.001)
	assert_almost_eq(float(gs_b.get("ui_scale")), 1.15, 0.001)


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
