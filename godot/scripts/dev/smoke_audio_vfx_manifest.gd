extends SceneTree
## Headless: prüft, ob Manifest-IDs in AudioManager/VfxManager registriert sind.
## Aufruf: godot --path godot --headless -s res://scripts/dev/smoke_audio_vfx_manifest.gd

func _init() -> void:
	call_deferred("_run")


func _run() -> void:
	var exit_code := 0
	var audio_missing: PackedStringArray = _missing_audio_ids()
	var vfx_missing: PackedStringArray = _missing_vfx_ids()
	if not audio_missing.is_empty():
		exit_code = 1
		push_error("Smoke: fehlende Audio-IDs (%d): %s" % [audio_missing.size(), ", ".join(audio_missing)])
	if not vfx_missing.is_empty():
		exit_code = 1
		push_error("Smoke: fehlende VFX-IDs (%d): %s" % [vfx_missing.size(), ", ".join(vfx_missing)])
	if exit_code == 0:
		print("Smoke: Audio/VFX-Manifest-IDs OK.")
	quit(exit_code)


func _missing_audio_ids() -> PackedStringArray:
	var data: Variant = _load_manifest_dict("audio_manifest.json")
	if data == null:
		return PackedStringArray(["(audio_manifest.json fehlt)"])
	if typeof(data) != TYPE_DICTIONARY:
		return PackedStringArray(["(audio_manifest parse)"])
	var assets: Array = data.get("assets", [])
	var missing: PackedStringArray = []
	for raw in assets:
		if not (raw is Dictionary):
			continue
		var id := str((raw as Dictionary).get("id", "")).strip_edges()
		if id.is_empty():
			continue
		if not AudioManager.has_event(id):
			missing.append(id)
	return missing


func _missing_vfx_ids() -> PackedStringArray:
	var data: Variant = _load_manifest_dict("vfx_manifest.json")
	if data == null:
		return PackedStringArray(["(vfx_manifest.json fehlt)"])
	if typeof(data) != TYPE_DICTIONARY:
		return PackedStringArray(["(vfx_manifest parse)"])
	var assets: Array = data.get("assets", [])
	var missing: PackedStringArray = []
	for raw in assets:
		if not (raw is Dictionary):
			continue
		var id := str((raw as Dictionary).get("id", "")).strip_edges()
		if id.is_empty():
			continue
		if not VfxManager.has_event(id):
			missing.append(id)
	return missing


func _load_manifest_dict(filename: String) -> Variant:
	for p in _manifest_path_candidates(filename):
		if not FileAccess.file_exists(p):
			continue
		var f := FileAccess.open(p, FileAccess.READ)
		if f == null:
			continue
		var parsed: Variant = JSON.parse_string(f.get_as_text())
		f.close()
		if parsed is Dictionary:
			return parsed
	return null


func _manifest_path_candidates(filename: String) -> Array[String]:
	var paths: Array[String] = []
	paths.append("res://data/%s" % filename)
	var project_root := ProjectSettings.globalize_path("res://")
	var repo_root := project_root.path_join("..").simplify_path()
	paths.append(repo_root.path_join("data/%s" % filename))
	return paths
