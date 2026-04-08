extends GutTest

# Covers: DV-001, DV-002, DV-003


func test_traits_have_unique_non_empty_keys_and_required_text_fields() -> void:
	var seen := {}
	for path in _list_tres("res://data/traits"):
		var trait_data := load(path) as TraitData
		assert_not_null(trait_data, "Trait must load: %s" % path)
		if trait_data == null:
			continue

		var key := trait_data.trait_key.strip_edges()
		assert_false(key.is_empty(), "trait_key must not be empty: %s" % path)
		assert_false(trait_data.display_name.strip_edges().is_empty(), "display_name must not be empty: %s" % path)
		assert_false(trait_data.description.strip_edges().is_empty(), "description must not be empty: %s" % path)
		assert_false(seen.has(key), "Duplicate trait_key `%s`" % key)
		seen[key] = true


func test_tracks_have_required_fields_and_valid_ranges() -> void:
	for path in _list_tres("res://data/tracks"):
		var track := load(path) as TrackData
		assert_not_null(track, "Track must load: %s" % path)
		if track == null:
			continue

		assert_false(track.track_name.strip_edges().is_empty(), "track_name must not be empty: %s" % path)
		assert_false(track.description.strip_edges().is_empty(), "description must not be empty: %s" % path)
		assert_true(track.length > 0.0, "length must be > 0: %s" % path)
		assert_true(track.humidity >= 0.0 and track.humidity <= 1.0, "humidity must be in [0,1]: %s" % path)
		assert_true(track.event_chance >= 0.0 and track.event_chance <= 1.0, "event_chance must be in [0,1]: %s" % path)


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
