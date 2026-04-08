extends Control
class_name UiPauseMenuOverlay

signal resume_pressed
signal settings_pressed
signal quit_to_menu_pressed

@onready var _dim: ColorRect = $Dim
@onready var _panel: Control = $Layout
@onready var _title: Label = $Layout/Margin/VBox/Title
@onready var _loadout_summary: RichTextLabel = $Layout/Margin/VBox/LoadoutSummary
@onready var _resume: Button = $Layout/Margin/VBox/ResumeButton
@onready var _settings: Button = $Layout/Margin/VBox/SettingsButton
@onready var _quit: Button = $Layout/Margin/VBox/QuitButton

var _tween: Tween


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	visible = false
	_dim.modulate = Color(1, 1, 1, 0)
	_panel.modulate = Color(1, 1, 1, 0)
	_panel.scale = Vector2.ONE
	_panel.resized.connect(_on_panel_resized)
	_on_panel_resized()
	_resume.pressed.connect(func() -> void: resume_pressed.emit())
	_settings.pressed.connect(func() -> void: settings_pressed.emit())
	_quit.pressed.connect(func() -> void: quit_to_menu_pressed.emit())
	_refresh_labels()


func _on_panel_resized() -> void:
	_panel.pivot_offset = _panel.size * 0.5


func _refresh_labels() -> void:
	_title.text = tr("UI_PAUSE_TITLE")
	_resume.text = tr("UI_PAUSE_RESUME")
	_settings.text = tr("UI_ACTION_SETTINGS")
	_quit.text = tr("UI_PAUSE_QUIT_TO_MENU")


func open_overlay() -> void:
	_refresh_labels()
	if _loadout_summary:
		_loadout_summary.text = "%s\n%s" % [tr("UI_RUN_LOADOUT_TITLE"), RunState.active_loadout_bbcode()]
	visible = true
	if UiMotion.reduced_motion():
		_dim.modulate.a = 1.0
		_panel.modulate.a = 1.0
		_panel.scale = Vector2.ONE
		return
	if _tween != null and _tween.is_valid():
		_tween.kill()
	_dim.modulate.a = 0.0
	_panel.modulate.a = 0.0
	_panel.scale = Vector2.ONE * UiMotion.SCALE_POP_IN_START
	_tween = create_tween()
	_tween.set_parallel(true)
	var td := _tween.tween_property(_dim, "modulate:a", 1.0, UiMotion.ms(UiMotion.MS_SCREEN_IN))
	UiMotion.apply_screen_ease(td)
	var tp := _tween.tween_property(_panel, "modulate:a", 1.0, UiMotion.ms(UiMotion.MS_SCREEN_IN))
	UiMotion.apply_primary_ease(tp)
	var ts := _tween.tween_property(_panel, "scale", Vector2.ONE, UiMotion.ms(UiMotion.MS_SCREEN_IN))
	UiMotion.apply_primary_ease(ts)


func close_overlay() -> void:
	if UiMotion.reduced_motion():
		visible = false
		_reset_panel_state()
		return
	if _tween != null and _tween.is_valid():
		_tween.kill()
	var d: float = UiMotion.ms(UiMotion.MS_FAST)
	_tween = create_tween()
	_tween.set_parallel(true)
	_tween.tween_property(_dim, "modulate:a", 0.0, d).set_trans(UiMotion.EASE_PRIMARY_TRANS).set_ease(Tween.EASE_IN)
	_tween.tween_property(_panel, "modulate:a", 0.0, d).set_trans(UiMotion.EASE_PRIMARY_TRANS).set_ease(Tween.EASE_IN)
	_tween.tween_property(_panel, "scale", Vector2.ONE * UiMotion.SCALE_POP_IN_START, d).set_trans(UiMotion.EASE_PRIMARY_TRANS).set_ease(
		Tween.EASE_IN
	)
	_tween.set_parallel(false)
	_tween.tween_callback(func() -> void:
		visible = false
		_reset_panel_state()
	)


func _reset_panel_state() -> void:
	_dim.modulate.a = 0.0
	_panel.modulate.a = 1.0
	_panel.scale = Vector2.ONE
