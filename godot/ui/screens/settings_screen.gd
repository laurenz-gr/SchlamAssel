extends Control
class_name UiSettingsScreen

signal language_changed(locale: String)
signal audio_level_changed(linear: float)
signal ui_scale_changed(scale_factor: float)
signal closed

@onready var _header: Control = $SafeArea/Layout/HeaderBar
@onready var _settings_panel: PanelContainer = $SafeArea/Layout/SettingsPanel
@onready var _language_label: Label = $SafeArea/Layout/SettingsPanel/Margin/Form/LanguageRow/LanguageLabel
@onready var _language_option: OptionButton = $SafeArea/Layout/SettingsPanel/Margin/Form/LanguageRow/LanguageOption
@onready var _audio_label: Label = $SafeArea/Layout/SettingsPanel/Margin/Form/AudioRow/AudioLabel
@onready var _audio_slider: HSlider = $SafeArea/Layout/SettingsPanel/Margin/Form/AudioRow/AudioSlider
@onready var _ui_scale_label: Label = $SafeArea/Layout/SettingsPanel/Margin/Form/UiScaleRow/UiScaleLabel
@onready var _ui_scale_slider: HSlider = $SafeArea/Layout/SettingsPanel/Margin/Form/UiScaleRow/UiScaleSlider
@onready var _reduced_motion_label: Label = $SafeArea/Layout/SettingsPanel/Margin/Form/ReducedMotionRow/ReducedMotionLabel
@onready var _reduced_motion_check: CheckBox = $SafeArea/Layout/SettingsPanel/Margin/Form/ReducedMotionRow/ReducedMotionCheck
@onready var _footer: UiFooterActionBar = $SafeArea/Layout/Footer/FooterActionBar
@onready var _footer_row: Control = $SafeArea/Layout/Footer

var _entry_tween: Tween


func _ready() -> void:
	_language_label.text = tr("UI_LABEL_LANGUAGE")
	_language_option.clear()
	_language_option.add_item(tr("LANGUAGE_GERMAN"), 0)
	_language_option.add_item(tr("LANGUAGE_ENGLISH"), 1)
	_audio_label.text = tr("UI_LABEL_AUDIO")
	_ui_scale_label.text = tr("UI_LABEL_UI_SCALE")
	_reduced_motion_label.text = tr("UI_LABEL_REDUCED_MOTION")
	_language_option.item_selected.connect(_on_language_selected)
	_audio_slider.value_changed.connect(_on_audio_slider_changed)
	_ui_scale_slider.value_changed.connect(_on_ui_scale_slider_changed)
	_reduced_motion_check.toggled.connect(_on_reduced_motion_toggled)
	_reduced_motion_check.tooltip_text = tr("UI_TOOLTIP_REDUCED_MOTION")
	_footer.present({"primary_key": "UI_ACTION_BACK", "secondary_hidden": true, "primary_disabled": false})
	_footer.primary_pressed.connect(func(_payload: Dictionary): closed.emit())
	present_from_state()


func present_from_state() -> void:
	if _entry_tween != null and _entry_tween.is_valid():
		_entry_tween.kill()
		_entry_tween = null
	var locale: String = TranslationServer.get_locale().substr(0, 2)
	_language_option.select(0 if locale == "de" else 1)
	_audio_slider.set_value_no_signal(GameState.master_volume_linear * 100.0)
	_ui_scale_slider.set_value_no_signal(GameState.ui_scale)
	_reduced_motion_check.set_pressed_no_signal(GameState.ui_reduced_motion)
	_header.call("present", {
		"title_key": "UI_SCREEN_SETTINGS_TITLE",
		"budget": RunState.budget,
		"race_index": maxi(1, RunState.current_race_index + 1),
		"race_total": RunState.RACES_PER_RUN,
		"show_tw": true,
		"tw_balance": GameState.get_tw_balance(),
	})


func play_entry_motion() -> void:
	if _entry_tween != null and _entry_tween.is_valid():
		_entry_tween.kill()
	var items: Array[CanvasItem] = []
	items.append(_header as CanvasItem)
	items.append(_settings_panel as CanvasItem)
	items.append(_footer_row as CanvasItem)
	_entry_tween = UiTweenHelpers.stagger_fade_in_canvas_items(
		items,
		self,
		UiMotion.MS_NORMAL,
		UiMotion.STAGGER_MS_LIST
	)


func _on_language_selected(index: int) -> void:
	language_changed.emit("de" if index == 0 else "en")


func _on_audio_slider_changed(value: float) -> void:
	audio_level_changed.emit(value / 100.0)


func _on_ui_scale_slider_changed(value: float) -> void:
	ui_scale_changed.emit(value)


func _on_reduced_motion_toggled(pressed: bool) -> void:
	GameState.set_ui_reduced_motion_and_save(pressed)
