extends Control
class_name RacerAsselView

@onready var _sprite: TextureRect = $HBox/Sprite
@onready var _panel: Panel = $HBox/Panel
@onready var _label: Label = $HBox/Panel/Label

var _base_name: String = ""
var _highlighted: bool = false

var _tex_idle: Texture2D
var _run_frames: Array[Texture2D] = []
var _hit_frames: Array[Texture2D] = []
var _special_frames: Array[Texture2D] = []
## Lose PNGs: move_1 / move_2 (Fallback ohne Master-Sheet)
var _tex_move_1: Texture2D
var _tex_move_2: Texture2D
var _racing: bool = false
var _anim_tick: int = 0
var _gesture_ticks_left: int = 0
var _gesture_src: Array[Texture2D] = []


func _ready() -> void:
	set_process(false)


func setup(a: AsselData) -> void:
	if a == null:
		return
	_base_name = a.localized_name()
	_highlighted = false
	_apply_nameplate_text()
	var sid := a.resolve_sprite_id()
	_run_frames.clear()
	_hit_frames.clear()
	_special_frames.clear()
	var mpath := GameAssetPaths.assel_master_sheet_path(sid)
	if ResourceLoader.exists(mpath):
		var master: Texture2D = load(mpath)
		_tex_idle = AsselMasterSheet.slice(master, 0, AsselMasterSheet.ROW_IDLE)
		for c in range(AsselMasterSheet.COLS):
			_run_frames.append(AsselMasterSheet.slice(master, c, AsselMasterSheet.ROW_RUN))
		var hit_cols := AsselMasterSheet.row_frame_count(AsselMasterSheet.ROW_HIT)
		for c in hit_cols:
			_hit_frames.append(AsselMasterSheet.slice(master, c, AsselMasterSheet.ROW_HIT))
		for c in range(AsselMasterSheet.COLS):
			_special_frames.append(AsselMasterSheet.slice(master, c, AsselMasterSheet.ROW_SPECIAL))
		_tex_move_1 = null
		_tex_move_2 = null
	else:
		_tex_idle = GameAssetPaths.load_texture(GameAssetPaths.assel_texture_path(sid, "idle"))
		_tex_move_1 = GameAssetPaths.load_texture(GameAssetPaths.assel_texture_path(sid, "move_1"))
		_tex_move_2 = GameAssetPaths.load_texture(GameAssetPaths.assel_texture_path(sid, "move_2"))
	if _tex_idle:
		_sprite.texture = _tex_idle
	else:
		_sprite.texture = null
	var sb := StyleBoxFlat.new()
	sb.bg_color = a.portrait_color
	sb.set_corner_radius_all(6)
	_panel.add_theme_stylebox_override("panel", sb)


func set_highlight(on: bool) -> void:
	_highlighted = on
	modulate = Color(1.15, 1.15, 1.0, 1.0) if on else Color.WHITE
	_apply_nameplate_text()


func _apply_nameplate_text() -> void:
	if not _panel.visible:
		_label.text = ""
		return
	_label.text = (
		("%s %s" % [tr("UI_RACE_YOUR_ASSEL_MARK"), _base_name]) if _highlighted else _base_name
	)


func set_racing(on: bool) -> void:
	_racing = on
	## Während des Rennens nur Sprite — Namen stehen in der Legende unter der Bahn.
	_panel.visible = not on
	custom_minimum_size = Vector2(52, 40) if on else Vector2(140, 40)
	_apply_nameplate_text()
	set_process(on or _gesture_ticks_left > 0)
	if not on:
		_gesture_ticks_left = 0
		_gesture_src.clear()
		if _tex_idle:
			_sprite.texture = _tex_idle
		_anim_tick = 0


func trigger_hit_gesture(ticks: int = 20) -> void:
	_start_gesture(_hit_frames if _hit_frames.size() >= 2 else _run_frames, ticks)


func trigger_special_gesture(ticks: int = 22) -> void:
	_start_gesture(_special_frames if _special_frames.size() >= 2 else _run_frames, ticks)


func _start_gesture(frames: Array[Texture2D], ticks: int) -> void:
	if frames.is_empty():
		return
	_gesture_src = frames
	_gesture_ticks_left = maxi(1, ticks)
	set_process(true)
	_anim_tick = 0


func _process(_delta: float) -> void:
	if _gesture_ticks_left > 0:
		_gesture_ticks_left -= 1
		_anim_tick += 1
		var fc: int = _gesture_src.size()
		var gi: int = int(floor(float(_anim_tick) / 4.0)) % maxi(1, fc)
		_sprite.texture = _gesture_src[gi]
		if _gesture_ticks_left > 0:
			return
		_gesture_src.clear()
	if not _racing:
		set_process(false)
		if _tex_idle:
			_sprite.texture = _tex_idle
		return
	_anim_tick += 1
	if _run_frames.size() >= 2:
		var ri: int = int(floor(float(_anim_tick) / 5.0)) % _run_frames.size()
		_sprite.texture = _run_frames[ri]
	elif _tex_move_1 and _tex_move_2:
		_sprite.texture = _tex_move_1 if (_anim_tick % 12) < 6 else _tex_move_2
	elif _tex_idle:
		_sprite.texture = _tex_idle
