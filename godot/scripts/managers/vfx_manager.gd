extends Node
## Zentrale VFX-API:
## - lädt `vfx_manifest.json`
## - spawnt VFX per ID mit optionalem Ziel-Node
## - erzeugt bei fehlenden Texturen einen klaren Fallback-Marker

signal manifest_loaded(asset_count: int, source_path: String)
signal vfx_event_missing(event_id: String)
signal vfx_spawned(event_id: String, filename: String)

const _CATEGORY_DIR := {
	"race": "res://assets_vfx/race",
	"ui": "res://assets_vfx/ui",
	"weather": "res://assets_vfx/weather",
	"rewards": "res://assets_vfx/rewards",
	"transitions": "res://assets_vfx/transitions"
}

const _FALLBACK_COLOR := {
	"race": Color(0.52, 0.76, 0.45, 0.95),
	"ui": Color(0.95, 0.78, 0.32, 0.95),
	"weather": Color(0.46, 0.68, 0.89, 0.95),
	"rewards": Color(0.99, 0.86, 0.42, 0.95),
	"transitions": Color(0.64, 0.58, 0.84, 0.95)
}

var _assets_by_id: Dictionary = {}
var _manifest_source_path: String = ""
var _missing_vfx_warned: Dictionary = {}
var _overlay: Control


func _ready() -> void:
	reload_manifest()
	get_tree().node_added.connect(_on_tree_node_added)
	call_deferred("_ensure_overlay")


func reload_manifest() -> bool:
	_assets_by_id.clear()
	_missing_vfx_warned.clear()
	_manifest_source_path = ""
	var manifest := _load_manifest_dict()
	if manifest.is_empty():
		push_warning("VfxManager: Kein gültiges Manifest gefunden.")
		return false
	var assets: Array = manifest.get("assets", [])
	for raw in assets:
		if not (raw is Dictionary):
			continue
		var entry := raw as Dictionary
		var event_id := str(entry.get("id", "")).strip_edges()
		if event_id.is_empty():
			continue
		_assets_by_id[event_id] = entry.duplicate(true)
	manifest_loaded.emit(_assets_by_id.size(), _manifest_source_path)
	return true


func has_event(event_id: String) -> bool:
	return _assets_by_id.has(event_id)


func spawn_event(event_id: String, target: CanvasItem = null, options: Dictionary = {}) -> Control:
	if not _assets_by_id.has(event_id):
		vfx_event_missing.emit(event_id)
		if not _missing_vfx_warned.has(event_id):
			_missing_vfx_warned[event_id] = true
			push_warning("VfxManager: Unbekannte Event-ID `%s`." % event_id)
		return null
	_ensure_overlay()
	if not is_instance_valid(_overlay):
		return null
	var entry := _assets_by_id[event_id] as Dictionary
	var filename := str(entry.get("filename", "")).strip_edges()
	var pos := _resolve_spawn_position(target, options)
	var size_px := float(options.get("size_px", 20.0))
	var duration := float(options.get("duration", _default_duration(entry)))
	var scale_mult := float(options.get("scale", 1.0))
	var node := _build_visual_node(entry, filename, size_px, options)
	node.position = pos - node.size * 0.5
	node.scale = Vector2.ONE * (0.75 * scale_mult)
	node.modulate.a = float(options.get("alpha", 1.0))
	node.z_index = int(options.get("z_index", 10))
	node.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_overlay.add_child(node)
	var tw := create_tween()
	tw.tween_property(node, "scale", Vector2.ONE * scale_mult, duration * 0.35).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tw.parallel().tween_property(node, "modulate:a", 0.0, duration).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN)
	tw.finished.connect(func() -> void:
		node.queue_free()
	)
	vfx_spawned.emit(event_id, filename)
	return node


func spawn_at_position(event_id: String, position: Vector2, options: Dictionary = {}) -> Control:
	var opts := options.duplicate(true)
	opts["position"] = position
	return spawn_event(event_id, null, opts)


func _build_visual_node(entry: Dictionary, filename: String, size_px: float, options: Dictionary) -> Control:
	var tex := _load_texture(entry, filename)
	if tex != null:
		var tex_rect := TextureRect.new()
		tex_rect.texture = tex
		tex_rect.size = Vector2(size_px, size_px)
		tex_rect.custom_minimum_size = tex_rect.size
		tex_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		tex_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		return tex_rect
	var rect := ColorRect.new()
	var category := str(entry.get("category", "")).strip_edges()
	rect.color = options.get("fallback_color", _FALLBACK_COLOR.get(category, Color(1, 1, 1, 0.95)))
	rect.size = Vector2(size_px, size_px)
	rect.custom_minimum_size = rect.size
	return rect


func _resolve_spawn_position(target: CanvasItem, options: Dictionary) -> Vector2:
	if options.has("position") and options["position"] is Vector2:
		return options["position"] as Vector2
	if is_instance_valid(target):
		if target is Control:
			return (target as Control).get_global_rect().get_center()
		return target.get_global_transform_with_canvas().origin
	if get_viewport() != null:
		return get_viewport().get_visible_rect().get_center()
	return Vector2.ZERO


func _default_duration(entry: Dictionary) -> float:
	var category := str(entry.get("category", "")).strip_edges()
	match category:
		"ui":
			return 0.25
		"race":
			return 0.3
		"rewards":
			return 0.45
		"transitions":
			return 0.5
		_:
			return 0.35


func _load_texture(entry: Dictionary, filename: String) -> Texture2D:
	if filename.is_empty():
		return null
	var path := _resolve_vfx_path(entry, filename)
	if path.is_empty():
		return null
	if not ResourceLoader.exists(path):
		return null
	return load(path) as Texture2D


func _resolve_vfx_path(entry: Dictionary, filename: String) -> String:
	var category := str(entry.get("category", "")).strip_edges()
	var base := str(_CATEGORY_DIR.get(category, "")).strip_edges()
	if base.is_empty():
		return ""
	return "%s/%s" % [base, filename]


func _on_tree_node_added(node: Node) -> void:
	if node == get_tree().current_scene:
		call_deferred("_ensure_overlay")


func _ensure_overlay() -> void:
	var scene := get_tree().current_scene
	if scene == null:
		return
	if is_instance_valid(_overlay):
		if _overlay.get_parent() != scene:
			_overlay.reparent(scene)
	else:
		_overlay = Control.new()
		_overlay.name = "VfxOverlay"
		_overlay.mouse_filter = Control.MOUSE_FILTER_IGNORE
		scene.add_child(_overlay)
		_overlay.owner = null
	_overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	_overlay.offset_left = 0.0
	_overlay.offset_top = 0.0
	_overlay.offset_right = 0.0
	_overlay.offset_bottom = 0.0
	_overlay.z_index = 200


func _load_manifest_dict() -> Dictionary:
	for p in _manifest_candidates():
		if not FileAccess.file_exists(p):
			continue
		var f := FileAccess.open(p, FileAccess.READ)
		if f == null:
			continue
		var text := f.get_as_text()
		var parsed: Variant = JSON.parse_string(text)
		if parsed is Dictionary:
			_manifest_source_path = p
			return parsed as Dictionary
	return {}


func _manifest_candidates() -> Array[String]:
	var paths: Array[String] = []
	paths.append("res://data/vfx_manifest.json")
	var project_root := ProjectSettings.globalize_path("res://")
	var repo_root := project_root.path_join("..").simplify_path()
	paths.append(repo_root.path_join("data/vfx_manifest.json"))
	return paths
