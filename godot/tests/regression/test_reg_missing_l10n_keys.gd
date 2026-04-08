extends GutTest

# Regression ID: REG-MISSING-L10N-KEYS
# Covers: L10N-001

const DE_PO := "res://localization/de.po"
const EN_PO := "res://localization/en.po"


func test_all_track_name_and_description_keys_exist_in_both_locales() -> void:
	var de := _extract_msgids(_read_text(DE_PO))
	var en := _extract_msgids(_read_text(EN_PO))

	for path in _list_tres("res://data/tracks"):
		var track := load(path) as TrackData
		assert_not_null(track, "Track must load: %s" % path)
		if track == null:
			continue
		assert_true(de.has(track.track_name), "Missing DE track_name key: %s" % track.track_name)
		assert_true(en.has(track.track_name), "Missing EN track_name key: %s" % track.track_name)
		assert_true(de.has(track.description), "Missing DE track description key: %s" % track.description)
		assert_true(en.has(track.description), "Missing EN track description key: %s" % track.description)


func _extract_msgids(po_text: String) -> Dictionary:
	var keys := {}
	for line in po_text.split("\n"):
		if line.begins_with("msgid "):
			var raw := line.trim_prefix("msgid ").strip_edges()
			var key := raw.trim_prefix("\"").trim_suffix("\"")
			if key.is_empty():
				continue
			keys[key] = true
	return keys


func _list_tres(dir_path: String) -> Array[String]:
	var out: Array[String] = []
	var dir := DirAccess.open(dir_path)
	assert_not_null(dir, "Directory must be readable: %s" % dir_path)
	if dir == null:
		return out
	dir.list_dir_begin()
	while true:
		var entry_name := dir.get_next()
		if entry_name.is_empty():
			break
		if dir.current_is_dir():
			continue
		if entry_name.ends_with(".tres"):
			out.append("%s/%s" % [dir_path, entry_name])
	dir.list_dir_end()
	out.sort()
	return out


func _read_text(path: String) -> String:
	if not FileAccess.file_exists(path):
		return ""
	var f := FileAccess.open(path, FileAccess.READ)
	if f == null:
		return ""
	return f.get_as_text()
