extends SceneTree

const TRAIT_DIR := "res://data/traits"
const TRACK_DIR := "res://data/tracks"
const UPGRADE_DIR := "res://data/upgrades"
const ASSEL_DIR := "res://data/assels"

var _issues := 0


func _initialize() -> void:
	_validate_traits()
	_validate_tracks()
	_validate_upgrades()
	_validate_assels()
	if _issues == 0:
		print("ValidateResources: OK")
		quit(0)
		return
	print("ValidateResources: %d issue(s)" % _issues)
	quit(1)


func _validate_traits() -> void:
	var seen := {}
	for path in _list_tres(TRAIT_DIR):
		var t := load(path) as TraitData
		if t == null:
			_fail("Trait not loadable: %s" % path)
			continue
		if t.trait_key.strip_edges().is_empty():
			_fail("Trait key missing: %s" % path)
		if t.display_name.strip_edges().is_empty():
			_fail("Trait display_name missing: %s" % path)
		if t.description.strip_edges().is_empty():
			_fail("Trait description missing: %s" % path)
		if seen.has(t.trait_key):
			_fail("Duplicate trait_key `%s`: %s and %s" % [t.trait_key, seen[t.trait_key], path])
		else:
			seen[t.trait_key] = path


func _validate_tracks() -> void:
	for path in _list_tres(TRACK_DIR):
		var t := load(path) as TrackData
		if t == null:
			_fail("Track not loadable: %s" % path)
			continue
		if t.track_name.strip_edges().is_empty():
			_fail("Track name missing: %s" % path)
		if t.description.strip_edges().is_empty():
			_fail("Track description missing: %s" % path)
		if t.length <= 0.0:
			_fail("Track length invalid: %s" % path)
		if t.event_chance < 0.0 or t.event_chance > 1.0:
			_fail("Track event_chance out of range [0,1]: %s" % path)
		if t.humidity < 0.0 or t.humidity > 1.0:
			_fail("Track humidity out of range [0,1]: %s" % path)


func _validate_upgrades() -> void:
	for path in _list_tres(UPGRADE_DIR):
		var u := load(path) as UpgradeData
		if u == null:
			_fail("Upgrade not loadable: %s" % path)
			continue
		if u.upgrade_name.strip_edges().is_empty():
			_fail("Upgrade name missing: %s" % path)
		if u.description.strip_edges().is_empty():
			_fail("Upgrade description missing: %s" % path)


func _validate_assels() -> void:
	for path in _list_tres(ASSEL_DIR):
		var a := load(path) as AsselData
		if a == null:
			_fail("Assel not loadable: %s" % path)
			continue
		if a.assel_name.strip_edges().is_empty():
			_fail("Assel name missing: %s" % path)
		if a.description.strip_edges().is_empty():
			_fail("Assel description missing: %s" % path)
		if a.base_speed <= 0.0:
			_fail("Assel base_speed invalid: %s" % path)
		for trait_ref in a.traits:
			if trait_ref == null:
				_fail("Assel contains null trait reference: %s" % path)


func _list_tres(dir_path: String) -> Array[String]:
	var out: Array[String] = []
	var dir := DirAccess.open(dir_path)
	if dir == null:
		_fail("Directory not readable: %s" % dir_path)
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


func _fail(message: String) -> void:
	_issues += 1
	push_error("ValidateResources: %s" % message)
