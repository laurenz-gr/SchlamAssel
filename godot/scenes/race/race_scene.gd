extends Control
## Sichtbare Side-on-Rennbahn; verbindet RaceSimulator mit Racer-Views.

signal race_completed(placements: Array[int])
signal race_event_kind(kind: String)
signal player_rank_updated(rank_human: int)
signal special_phase_changed(phase_idx: int, phase_total: int)
signal race_phase_changed(phase: int)

const RACER_SCENE := preload("res://scenes/race/racer_assel.tscn")
const LANE_SCENE := preload("res://scenes/race/lane.tscn")

@export var race_width: float = 860.0
@export var lane_height: float = 42.0
@export var lane_start_y: float = 36.0
## Sanfte Kamera: Mischung Spieler (Gewicht) / Spitzenreiter.
@export var follow_camera_enabled: bool = true
@export var follow_player_weight: float = 0.72
@export var follow_lerp: float = 0.16

@onready var _sim: RaceSimulator = $RaceSimulator
@onready var _track_pan: Control = $TrackPan
@onready var _backdrop: TextureRect = $TrackPan/Backdrop
@onready var _track_bed: TextureRect = $TrackPan/TrackBed
@onready var _event_overlay: TextureRect = $TrackPan/EventOverlay
@onready var _event_callout: PanelContainer = $TrackPan/EventCallout
@onready var _event_callout_icon: TextureRect = $TrackPan/EventCallout/Margin/Row/Icon
@onready var _event_callout_label: Label = $TrackPan/EventCallout/Margin/Row/Label
@onready var _racers_root: Control = $TrackPan/RacersRoot
@onready var _lanes_root: Control = $TrackPan/LanesRoot
@onready var _finish_line: ColorRect = $TrackPan/FinishLine

var _racer_views: Array[Control] = []
var _announcement_callback: Callable
var _player_idx: int = 0
var _last_progresses: PackedFloat32Array = PackedFloat32Array()
var _last_emitted_player_rank: int = -1
var _pan_smooth: float = 0.0
var _event_flash_tween: Tween
var _event_callout_tween: Tween
var _event_callout_styles: Dictionary = {}


func _ready() -> void:
	_sim.announcement.connect(_forward_announcement)
	_sim.event_kind_emitted.connect(_on_event_kind)
	_sim.positions_updated.connect(_on_positions)
	_sim.race_finished.connect(_on_finished)
	_sim.special_phase_changed.connect(_on_special_phase_changed)
	_sim.race_phase_changed.connect(_on_race_phase_changed)
	_finish_line.position.x = 32.0 + race_width
	_apply_track_visuals(null)
	_reset_event_callout()


func _apply_track_visuals(track: TrackData) -> void:
	var surface := TrackData.SurfaceType.MOSS
	if track != null:
		surface = track.surface_type
	var bd := GameAssetPaths.load_texture(GameAssetPaths.race_backdrop_path())
	if is_instance_valid(_backdrop):
		_backdrop.texture = bd
		_backdrop.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		_backdrop.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		_backdrop.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	var tile := GameAssetPaths.load_texture(GameAssetPaths.track_tile_path(surface))
	if is_instance_valid(_track_bed):
		_track_bed.texture = tile
		_track_bed.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		_track_bed.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		_track_bed.stretch_mode = TextureRect.STRETCH_TILE
		_track_bed.texture_repeat = CanvasItem.TEXTURE_REPEAT_ENABLED


func _on_race_phase_changed(phase: int) -> void:
	race_phase_changed.emit(phase)


func enter_countdown_phase() -> void:
	_sim.enter_countdown_phase()


func set_announcement_sink(cb: Callable) -> void:
	_announcement_callback = cb


func prepare(assels: Array[AsselData], track: TrackData, run: RunState, player_idx: int, race_seed: int = 0) -> void:
	_player_idx = player_idx
	_last_progresses = PackedFloat32Array()
	_last_emitted_player_rank = -1
	_pan_smooth = 0.0
	_track_pan.position.x = 0.0
	_reset_event_callout()
	_apply_track_visuals(track)
	for c in _lanes_root.get_children():
		c.queue_free()
	for i in assels.size():
		var lane := LANE_SCENE.instantiate()
		if lane is ColorRect:
			var lane_rect := lane as ColorRect
			lane_rect.size = Vector2(race_width + 40.0, 5.0)
			lane_rect.position = Vector2(24.0, lane_start_y + float(i) * lane_height + 28.0)
			var stripe_a := Color(0.12, 0.14, 0.18, 0.42)
			var stripe_b := Color(0.08, 0.1, 0.14, 0.38)
			lane_rect.color = stripe_a if (i % 2 == 0) else stripe_b
		_lanes_root.add_child(lane)
	for c in _racers_root.get_children():
		c.queue_free()
	_racer_views.clear()
	for i in assels.size():
		var rv: Control = RACER_SCENE.instantiate()
		_racers_root.add_child(rv)
		if rv is RacerAsselView:
			var v := rv as RacerAsselView
			v.setup(assels[i])
			v.set_highlight(i == player_idx)
			v.set_racing(false)
		_racer_views.append(rv)
		rv.position = Vector2(32.0, lane_start_y + float(i) * lane_height)
	_sim.setup(assels, track, run, player_idx, race_seed)


func start_race() -> void:
	for rv in _racer_views:
		if rv is RacerAsselView:
			(rv as RacerAsselView).set_racing(true)
	_sim.start_race()


func stop_race() -> void:
	_sim.stop_race()
	for rv in _racer_views:
		if rv is RacerAsselView:
			(rv as RacerAsselView).set_racing(false)


func _forward_announcement(t: String) -> void:
	if _announcement_callback.is_valid():
		_announcement_callback.call(t)


func _on_positions(progresses: PackedFloat32Array, _names: PackedStringArray) -> void:
	_last_progresses = progresses.duplicate()
	for i in _racer_views.size():
		if i >= progresses.size():
			break
		var x := 32.0 + clampf(progresses[i], 0.0, 1.0) * race_width
		_racer_views[i].position.x = x
	_update_track_follow()
	var rank := _current_player_rank(progresses)
	if rank != _last_emitted_player_rank:
		_last_emitted_player_rank = rank
		player_rank_updated.emit(rank)


func _racer_focus_x(idx: int) -> float:
	if idx < 0 or idx >= _racer_views.size():
		return 32.0 + race_width * 0.5
	var rv: Control = _racer_views[idx]
	return rv.position.x + rv.size.x * 0.45


func _leader_idx(progresses: PackedFloat32Array) -> int:
	if progresses.is_empty():
		return 0
	var best := 0
	var pmax := progresses[0]
	for i in range(1, progresses.size()):
		if progresses[i] > pmax:
			pmax = progresses[i]
			best = i
	return best


func _track_right_extent() -> float:
	return 32.0 + race_width + 56.0


func _update_track_follow() -> void:
	if not follow_camera_enabled or _racer_views.is_empty() or _last_progresses.is_empty():
		_track_pan.position.x = _pan_smooth
		return
	var view_w: float = size.x
	if view_w < 8.0:
		return
	var center := view_w * 0.5
	var li := _leader_idx(_last_progresses)
	var lx := _racer_focus_x(li)
	var px := _racer_focus_x(_player_idx)
	var focus_x := lerpf(lx, px, clampf(follow_player_weight, 0.0, 1.0))
	var right_x := _track_right_extent()
	var min_pan := minf(0.0, view_w - right_x)
	var target_pan := clampf(center - focus_x, min_pan, 0.0)
	_pan_smooth = lerpf(_pan_smooth, target_pan, clampf(follow_lerp, 0.05, 1.0))
	_track_pan.position.x = _pan_smooth


func _on_finished(order: Array[int]) -> void:
	for rv in _racer_views:
		if rv is RacerAsselView:
			(rv as RacerAsselView).set_racing(false)
	race_completed.emit(order)


func _apply_event_gestures(kind: String) -> void:
	if _last_progresses.is_empty() or _racer_views.is_empty():
		return
	var leader := _leader_idx(_last_progresses)
	var n := _racer_views.size()
	match kind:
		"drop":
			_pulse_row_for_index(leader, true)
		"heat":
			var mid := clampi(leader + (1 if leader == 0 else -1), 0, n - 1)
			_pulse_row_for_index(mid, false)
		"gravel":
			for i in n:
				_pulse_row_for_index(i, true, 14)
		"food":
			_pulse_row_for_index(_player_idx, false)
		"pack":
			var avg := 0.0
			for p in _last_progresses:
				avg += p
			avg /= float(max(1, _last_progresses.size()))
			for i in n:
				if absf(_last_progresses[i] - avg) < 0.055:
					_pulse_row_for_index(i, true, 16)
		"draft":
			_pulse_row_for_index(_player_idx, false, 26)
		_:
			pass


func _pulse_row_for_index(idx: int, use_hit: bool, ticks: int = 20) -> void:
	if idx < 0 or idx >= _racer_views.size():
		return
	var rv: Control = _racer_views[idx]
	if rv is RacerAsselView:
		var v := rv as RacerAsselView
		if use_hit:
			v.trigger_hit_gesture(ticks)
		else:
			v.trigger_special_gesture(ticks)


func _on_event_kind(kind: String) -> void:
	_apply_event_gestures(kind)
	_flash_event_overlay(kind)
	_show_event_callout(kind)
	race_event_kind.emit(kind)


func _flash_event_overlay(kind: String) -> void:
	if not is_instance_valid(_event_overlay):
		return
	var path := GameAssetPaths.race_event_overlay_path(kind)
	if path.is_empty() or not ResourceLoader.exists(path):
		return
	var tex: Texture2D = load(path) as Texture2D
	if tex == null:
		return
	_event_overlay.texture = tex
	_event_overlay.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_position_event_overlay(kind)
	if _event_flash_tween != null and _event_flash_tween.is_valid():
		_event_flash_tween.kill()
	_event_overlay.modulate.a = 0.0
	_event_flash_tween = create_tween()
	_event_flash_tween.tween_property(_event_overlay, "modulate:a", 0.88, 0.07).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	_event_flash_tween.tween_property(_event_overlay, "modulate:a", 0.0, 0.36).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN)


func _reset_event_callout() -> void:
	if not is_instance_valid(_event_callout):
		return
	if _event_callout_tween != null and _event_callout_tween.is_valid():
		_event_callout_tween.kill()
	_event_callout_tween = null
	_event_callout.visible = false
	_event_callout.modulate = Color(1, 1, 1, 0)
	_event_callout.scale = Vector2.ONE
	if is_instance_valid(_event_callout_label):
		_event_callout_label.visible = false
		_event_callout_label.text = ""


func _show_event_callout(kind: String) -> void:
	if not is_instance_valid(_event_callout):
		return
	var tex := GameAssetPaths.load_texture(GameAssetPaths.race_event_overlay_path(kind))
	_event_callout_icon.texture = tex
	_event_callout_icon.visible = tex != null
	_event_callout_label.text = ""
	_event_callout_label.visible = false
	_apply_event_callout_style(kind)
	_position_event_callout(kind)
	if _event_callout_tween != null and _event_callout_tween.is_valid():
		_event_callout_tween.kill()
	_event_callout.visible = true
	_event_callout.modulate = Color(1, 1, 1, 0)
	_event_callout.scale = Vector2(0.94, 0.94)
	_event_callout_tween = create_tween()
	_event_callout_tween.tween_property(_event_callout, "modulate:a", 1.0, 0.08).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	_event_callout_tween.parallel().tween_property(_event_callout, "scale", Vector2.ONE, 0.11).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	_event_callout_tween.tween_interval(0.28)
	_event_callout_tween.tween_property(_event_callout, "modulate:a", 0.0, 0.22).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	_event_callout_tween.finished.connect(func() -> void:
		if is_instance_valid(_event_callout):
			_event_callout.visible = false
	)


func _event_callout_label_for(kind: String) -> String:
	match kind:
		"drop":
			return tr("UI_RACE_CALLOUT_DROP")
		"heat":
			return tr("UI_RACE_CALLOUT_HEAT")
		"gravel":
			return tr("UI_RACE_CALLOUT_GRAVEL")
		"food":
			return tr("UI_RACE_CALLOUT_FOOD")
		"pack":
			return tr("UI_RACE_CALLOUT_PACK")
		"draft":
			return tr("UI_RACE_CALLOUT_DRAFT")
		_:
			return _event_trigger_label(kind)


func _event_trigger_label(kind: String) -> String:
	match kind:
		"drop":
			return tr("UI_RACE_TRIGGER_DROP")
		"heat":
			return tr("UI_RACE_TRIGGER_HEAT")
		"gravel":
			return tr("UI_RACE_TRIGGER_GRAVEL")
		"food":
			return tr("UI_RACE_TRIGGER_FOOD")
		"pack":
			return tr("UI_RACE_TRIGGER_PACK")
		"draft":
			return tr("UI_RACE_TRIGGER_DRAFT")
		_:
			return kind


func _apply_event_callout_style(kind: String) -> void:
	var style := _cached_event_callout_style(kind)
	_event_callout.add_theme_stylebox_override("panel", style)
	_event_callout_label.modulate = _event_callout_fg_color(kind)


func _cached_event_callout_style(kind: String) -> StyleBoxFlat:
	var cached: Variant = _event_callout_styles.get(kind, null)
	if cached is StyleBoxFlat:
		return cached as StyleBoxFlat
	var style := StyleBoxFlat.new()
	style.bg_color = _event_callout_bg_color(kind)
	style.border_color = Color(0.96, 0.98, 1.0, 0.18)
	style.set_corner_radius_all(6)
	style.set_border_width_all(1)
	style.content_margin_left = 2
	style.content_margin_right = 2
	style.content_margin_top = 1
	style.content_margin_bottom = 1
	_event_callout_styles[kind] = style
	return style


func _event_callout_bg_color(kind: String) -> Color:
	match kind:
		"drop":
			return Color(0.07, 0.19, 0.25, 0.94)
		"heat":
			return Color(0.28, 0.12, 0.08, 0.94)
		"gravel":
			return Color(0.23, 0.19, 0.11, 0.94)
		"food":
			return Color(0.1, 0.22, 0.12, 0.94)
		"pack":
			return Color(0.24, 0.12, 0.25, 0.94)
		"draft":
			return Color(0.08, 0.22, 0.19, 0.94)
		_:
			return Color(0.12, 0.14, 0.18, 0.94)


func _event_callout_fg_color(kind: String) -> Color:
	match kind:
		"drop":
			return Color(0.78, 0.94, 1.0, 1.0)
		"heat":
			return Color(1.0, 0.86, 0.7, 1.0)
		"gravel":
			return Color(0.95, 0.89, 0.73, 1.0)
		"food":
			return Color(0.82, 1.0, 0.8, 1.0)
		"pack":
			return Color(1.0, 0.84, 1.0, 1.0)
		"draft":
			return Color(0.78, 1.0, 0.94, 1.0)
		_:
			return Color(0.96, 0.98, 1.0, 1.0)


func _position_event_callout(kind: String) -> void:
	var idx := _event_focus_index(kind)
	var focus_x := 32.0 + race_width * 0.5
	var focus_y := size.y * 0.5
	if idx >= 0 and idx < _racer_views.size():
		var rv := _racer_views[idx] as Control
		focus_x = rv.position.x + 10.0
		focus_y = rv.position.y - 10.0
	var callout_size := Vector2(104.0, 28.0)
	if kind == "heat":
		focus_y -= 10.0
	elif kind == "pack":
		focus_x -= 12.0
	elif kind == "draft":
		focus_x += 18.0
	var half_w := callout_size.x * 0.5
	var half_h := callout_size.y * 0.5
	focus_x = clampf(focus_x, 20.0 + half_w, 32.0 + race_width - half_w)
	focus_y = clampf(focus_y, 18.0 + half_h, size.y - 18.0 - half_h)
	_event_callout.position = Vector2(focus_x - half_w, focus_y - half_h)
	_event_callout.size = callout_size


func _position_event_overlay(kind: String) -> void:
	_event_overlay.set_anchors_and_offsets_preset(Control.PRESET_TOP_LEFT)
	_event_overlay.pivot_offset = _event_overlay.size * 0.5
	var idx := _event_focus_index(kind)
	var focus_x := 32.0 + race_width * 0.5
	var focus_y := size.y * 0.5
	if idx >= 0 and idx < _racer_views.size():
		var rv := _racer_views[idx] as Control
		focus_x = rv.position.x + 28.0
		focus_y = rv.position.y + 14.0
	match kind:
		"heat":
			focus_y -= 18.0
		"draft":
			focus_x += 28.0
		"pack":
			focus_x -= 20.0
	var half_w := _event_overlay.size.x * 0.5
	var half_h := _event_overlay.size.y * 0.5
	focus_x = clampf(focus_x, 24.0 + half_w, 32.0 + race_width - half_w)
	focus_y = clampf(focus_y, 24.0 + half_h, size.y - 24.0 - half_h)
	_event_overlay.position = Vector2(focus_x - half_w, focus_y - half_h)


func _event_focus_index(kind: String) -> int:
	if _racer_views.is_empty():
		return -1
	match kind:
		"food", "draft":
			return clampi(_player_idx, 0, _racer_views.size() - 1)
		"drop", "gravel":
			return _leader_idx(_last_progresses)
		"heat":
			var leader := _leader_idx(_last_progresses)
			return clampi(leader + (1 if leader == 0 else -1), 0, _racer_views.size() - 1)
		"pack":
			var avg := 0.0
			for p in _last_progresses:
				avg += p
			avg /= float(max(1, _last_progresses.size()))
			var best_idx := 0
			var best_delta := INF
			for i in _last_progresses.size():
				var delta := absf(_last_progresses[i] - avg)
				if delta < best_delta:
					best_delta = delta
					best_idx = i
			return best_idx
		_:
			return _leader_idx(_last_progresses)


func _on_special_phase_changed(phase_idx: int, phase_total: int) -> void:
	special_phase_changed.emit(phase_idx, phase_total)


func _current_player_rank(progresses: PackedFloat32Array) -> int:
	if _player_idx < 0 or _player_idx >= progresses.size():
		return 1
	var player_progress := progresses[_player_idx]
	var ahead := 0
	for i in progresses.size():
		if i == _player_idx:
			continue
		if progresses[i] > player_progress:
			ahead += 1
	return ahead + 1


func checkpoint_leader_idx() -> int:
	return _sim.checkpoint_leader_idx()


func mid_event_trigger_count() -> int:
	return _sim.mid_event_trigger_count()
