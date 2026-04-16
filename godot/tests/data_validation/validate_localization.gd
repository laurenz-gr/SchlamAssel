extends SceneTree

const DE_PO := "res://localization/de.po"
const EN_PO := "res://localization/en.po"
const TRANSLATIONS_CSV := "res://localization/translations.csv"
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

var _issues := 0


func _initialize() -> void:
	var de_text := _read_text(DE_PO)
	var en_text := _read_text(EN_PO)
	var csv_text := _read_text(TRANSLATIONS_CSV)
	var unlock_text := _read_text(UNLOCK_MANIFEST)

	if de_text.is_empty() or en_text.is_empty() or csv_text.is_empty() or unlock_text.is_empty():
		_fail("Localization files missing/unreadable.")
		_finish()
		return

	var de_keys := _extract_msgids(de_text)
	var en_keys := _extract_msgids(en_text)
	var required := _collect_required_keys()
	for key in required:
		if not de_keys.has(key):
			_fail("Missing DE key: %s" % key)
		if not en_keys.has(key):
			_fail("Missing EN key: %s" % key)

	_check_ascii_umlaut_replacements(de_text, "de.po")
	_check_ascii_umlaut_replacements(unlock_text, "unlock_manifest.json")
	_check_placeholder_mismatch(de_text, en_text)

	_finish()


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


func _check_ascii_umlaut_replacements(text: String, source_label: String) -> void:
	var lower := text.to_lower()
	for bad in ASCII_UMLAUT_REPLACEMENTS:
		if lower.find(bad) >= 0:
			_fail("Potential ASCII umlaut replacement found in %s: `%s`" % [source_label, bad])


func _check_placeholder_mismatch(de_text: String, en_text: String) -> void:
	var de_map := _msgid_to_msgstr_map(de_text)
	var en_map := _msgid_to_msgstr_map(en_text)
	for key in de_map.keys():
		if not en_map.has(key):
			continue
		var de_count := _count_placeholders(de_map[key])
		var en_count := _count_placeholders(en_map[key])
		if de_count != en_count:
			_fail("Placeholder mismatch for key `%s`: de=%d en=%d" % [key, de_count, en_count])


func _msgid_to_msgstr_map(po_text: String) -> Dictionary:
	var out := {}
	var lines := po_text.split("\n")
	var current_key := ""
	for line in lines:
		if line.begins_with("msgid "):
			current_key = line.trim_prefix("msgid ").strip_edges().trim_prefix("\"").trim_suffix("\"")
		elif line.begins_with("msgstr ") and not current_key.is_empty():
			var value := line.trim_prefix("msgstr ").strip_edges().trim_prefix("\"").trim_suffix("\"")
			out[current_key] = value
			current_key = ""
	return out


func _count_placeholders(text: String) -> int:
	var count := 0
	for i in range(text.length()):
		if text.unicode_at(i) == 37:
			count += 1
	return count


func _add_key(out: PackedStringArray, maybe_key: String) -> void:
	var key := maybe_key.strip_edges()
	if key.is_empty():
		return
	if _looks_like_localization_key(key) and not out.has(key):
		out.append(key)


func _looks_like_localization_key(text: String) -> bool:
	for i in range(text.length()):
		var c := text.substr(i, 1)
		if (
			(c >= "A" and c <= "Z")
			or (c >= "0" and c <= "9")
			or c == "_"
		):
			continue
		return false
	return true


func _list_tres(dir_path: String) -> Array[String]:
	var out: Array[String] = []
	var dir := DirAccess.open(dir_path)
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


func _fail(message: String) -> void:
	_issues += 1
	push_error("ValidateLocalization: %s" % message)


func _finish() -> void:
	if _issues == 0:
		print("ValidateLocalization: OK")
		quit(0)
		return
	print("ValidateLocalization: %d issue(s)" % _issues)
	quit(1)
