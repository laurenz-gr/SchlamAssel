extends SceneTree

const FILES := [
	"res://localization/translations.csv",
	"res://localization/de.po",
	"res://localization/en.po"
]

const REQUIRED_GERMAN_SNIPPETS := [
	"wählen",
	"Wettbüro",
	"Tröpfel-Toni",
	"Außenseiter",
	"für",
	"ü"
]


func _initialize() -> void:
	var issues := 0
	for file_path in FILES:
		var text := _read_text(file_path)
		if text.is_empty():
			push_error("UTF8Guard: Could not read file: %s" % file_path)
			issues += 1
			continue
		if text.find("�") >= 0:
			push_error("UTF8Guard: Replacement character found in %s" % file_path)
			issues += 1
		if not _contains_utf8_chars(text):
			push_error("UTF8Guard: Expected UTF-8 chars missing in %s" % file_path)
			issues += 1
	var german_blob := _read_text("res://localization/de.po")
	for snippet in REQUIRED_GERMAN_SNIPPETS:
		if german_blob.find(snippet) < 0:
			push_error("UTF8Guard: Missing snippet `%s` in de.po" % snippet)
			issues += 1
	if issues == 0:
		print("UTF8Guard: OK")
		quit(0)
		return
	print("UTF8Guard: %d issue(s)" % issues)
	quit(1)


func _read_text(file_path: String) -> String:
	if not FileAccess.file_exists(file_path):
		return ""
	var f := FileAccess.open(file_path, FileAccess.READ)
	if f == null:
		return ""
	return f.get_as_text()


func _contains_utf8_chars(text: String) -> bool:
	return (
		text.find("ä") >= 0
		or text.find("ö") >= 0
		or text.find("ü") >= 0
		or text.find("Ä") >= 0
		or text.find("Ö") >= 0
		or text.find("Ü") >= 0
		or text.find("ß") >= 0
	)
