extends GutTest

# Covers: DV-006, L10N-001, L10N-002

const DE_PO := "res://localization/de.po"
const EN_PO := "res://localization/en.po"
const UNLOCK_MANIFEST := "res://../data/unlock_manifest.json"
const ASCII_UMLAUT_REPLACEMENTS := [
	"aussen",
	"ausloes",
	"erhoeh",
	"frueh",
	"fuer",
	"koeder",
	"koenn",
	"nachzueg",
	"oeff",
	"ploetz",
	"pruef",
	"spaet",
	"ueber",
	"verstaerk",
	"waechs",
	"waerm",
]


func test_all_data_localization_keys_exist_in_de_and_en() -> void:
	var de_keys := _extract_msgids(_read_text(DE_PO))
	var en_keys := _extract_msgids(_read_text(EN_PO))
	var required := _collect_required_keys()

	for key in required:
		assert_true(de_keys.has(key), "Missing key in de.po: %s" % key)
		assert_true(en_keys.has(key), "Missing key in en.po: %s" % key)


func test_de_visible_text_has_no_ascii_umlaut_replacement_patterns() -> void:
	_assert_no_ascii_umlaut_replacements(_read_text(DE_PO), "de.po")


func test_runtime_german_manifest_has_no_ascii_umlaut_replacement_patterns() -> void:
	_assert_no_ascii_umlaut_replacements(_read_text(UNLOCK_MANIFEST), "unlock_manifest.json")


func _collect_required_keys() -> PackedStringArray:
	var out := PackedStringArray()
	for path in _list_tres("res://data/assels"):
		var a := load(path) as AsselData
		if a:
			_add_key(out, a.assel_name)
			_add_key(out, a.species_style)
			_add_key(out, a.description)
	for path in _list_tres("res://data/traits"):
		var t := load(path) as TraitData
		if t:
			_add_key(out, t.display_name)
			_add_key(out, t.description)
	for path in _list_tres("res://data/tracks"):
		var track_data := load(path) as TrackData
		if track_data:
			_add_key(out, track_data.track_name)
			_add_key(out, track_data.description)
	for path in _list_tres("res://data/upgrades"):
		var u := load(path) as UpgradeData
		if u:
			_add_key(out, u.upgrade_name)
			_add_key(out, u.description)
	return out


func _add_key(out: PackedStringArray, value: String) -> void:
	var key := value.strip_edges()
	if key.is_empty():
		return
	if not _looks_like_localization_key(key):
		return
	if not out.has(key):
		out.append(key)


func _looks_like_localization_key(text: String) -> bool:
	for i in range(text.length()):
		var c := text.substr(i, 1)
		if ((c >= "A" and c <= "Z") or (c >= "0" and c <= "9") or c == "_"):
			continue
		return false
	return true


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


func _assert_no_ascii_umlaut_replacements(text: String, source_label: String) -> void:
	var lower := text.to_lower()
	for bad in ASCII_UMLAUT_REPLACEMENTS:
		assert_eq(
			lower.find(bad),
			-1,
			"ASCII umlaut replacement should not appear in %s: %s" % [source_label, bad]
		)
