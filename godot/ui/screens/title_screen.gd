extends Control
class_name UiTitleScreen

signal start_requested
signal settings_requested

@onready var _title: Label = $SafeArea/Layout/Title
@onready var _subtitle: Label = $SafeArea/Layout/SubTitle
@onready var _meta_strip: Label = $SafeArea/Layout/MetaStrip
@onready var _buttons: HBoxContainer = $SafeArea/Layout/Buttons
@onready var _start: Button = $SafeArea/Layout/Buttons/StartButton
@onready var _settings: Button = $SafeArea/Layout/Buttons/SettingsButton

var _entry_tween: Tween


func _ready() -> void:
	_title.text = tr("UI_TITLE_NAME")
	_subtitle.text = tr("UI_TITLE_SUBTITLE")
	_start.text = tr("UI_ACTION_START")
	_settings.text = tr("UI_ACTION_SETTINGS")
	_start.pressed.connect(func(): start_requested.emit())
	_settings.pressed.connect(func(): settings_requested.emit())
	GameState.profile_changed.connect(_refresh_meta_strip)
	_refresh_meta_strip()
	if not UiMotion.reduced_motion():
		_prep_title_stagger_alpha()
		call_deferred("play_entry_motion")


func _prep_title_stagger_alpha() -> void:
	_title.modulate.a = 0.0
	_subtitle.modulate.a = 0.0
	_meta_strip.modulate.a = 0.0
	for c in _buttons.get_children():
		if c is CanvasItem:
			(c as CanvasItem).modulate.a = 0.0


func play_entry_motion() -> void:
	if _entry_tween != null and _entry_tween.is_valid():
		_entry_tween.kill()
	var items: Array[CanvasItem] = []
	items.append(_title as CanvasItem)
	items.append(_subtitle as CanvasItem)
	items.append(_meta_strip as CanvasItem)
	for c in _buttons.get_children():
		if c is CanvasItem:
			items.append(c as CanvasItem)
	_entry_tween = UiTweenHelpers.stagger_fade_in_canvas_items(
		items,
		self,
		UiMotion.MS_NORMAL,
		UiMotion.STAGGER_MS_HERO
	)


func _refresh_meta_strip() -> void:
	if _meta_strip == null:
		return
	_meta_strip.text = GameState.localized_main_menu_teaser()
	_meta_strip.tooltip_text = "%s\n\n%s\n\n%s" % [
		tr("UI_TITLE_META_STRIP_TOOLTIP"),
		GameState.localized_meta_summary(),
		GameState.localized_unlock_summary(),
	]


func refresh_from_state() -> void:
	if _entry_tween != null and _entry_tween.is_valid():
		_entry_tween.kill()
		_entry_tween = null
	_title.modulate.a = 1.0
	_subtitle.modulate.a = 1.0
	_meta_strip.modulate.a = 1.0
	for c in _buttons.get_children():
		if c is CanvasItem:
			(c as CanvasItem).modulate.a = 1.0
	_title.text = tr("UI_TITLE_NAME")
	_subtitle.text = tr("UI_TITLE_SUBTITLE")
	_refresh_meta_strip()
