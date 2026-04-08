extends Control
class_name UiMainMenuScreen

signal new_run_requested
signal continue_requested
signal meta_requested
signal settings_requested
signal info_requested
signal quit_requested

@onready var _header: Control = $SafeArea/Layout/HeaderBar
@onready var _hero_head: Label = $SafeArea/Layout/HeroFrame/HeroMargin/HeroHBox/HeroTextCol/HeroHead
@onready var _hero_teaser: Label = $SafeArea/Layout/HeroFrame/HeroMargin/HeroHBox/HeroTextCol/HeroTeaser
@onready var _hero_hint: Label = $SafeArea/Layout/HeroFrame/HeroMargin/HeroHBox/HeroTextCol/HeroHint
@onready var _meta_strip: Label = $SafeArea/Layout/MetaStrip
@onready var _actions: VBoxContainer = $SafeArea/Layout/Actions
@onready var _continue: Button = $SafeArea/Layout/Actions/ContinueButton
@onready var _new_run: Button = $SafeArea/Layout/Actions/NewRunButton
@onready var _meta: Button = $SafeArea/Layout/Actions/MetaButton
@onready var _settings: Button = $SafeArea/Layout/Actions/SettingsButton
@onready var _info: Button = $SafeArea/Layout/Actions/InfoButton
@onready var _version_label: Label = $SafeArea/Layout/FooterRow/VersionLabel
@onready var _quit: Button = $SafeArea/Layout/FooterRow/QuitButton

var _entry_tween: Tween

func _ready() -> void:
	_continue.text = tr("UI_ACTION_CONTINUE_RUN")
	_new_run.text = tr("UI_ACTION_NEW_RUN")
	_meta.text = tr("UI_ACTION_META")
	_settings.text = tr("UI_ACTION_SETTINGS")
	_info.text = tr("UI_ACTION_INFO")
	_quit.text = tr("UI_ACTION_QUIT_GAME")
	_continue.pressed.connect(func(): continue_requested.emit())
	_new_run.pressed.connect(func(): new_run_requested.emit())
	_meta.pressed.connect(func(): meta_requested.emit())
	_settings.pressed.connect(func(): settings_requested.emit())
	_info.pressed.connect(func(): info_requested.emit())
	_quit.pressed.connect(func(): quit_requested.emit())
	GameState.profile_changed.connect(_refresh_meta_strip)
	RunState.resume_snapshot_changed.connect(_refresh_resume_state)
	present_from_state()


func _refresh_meta_strip() -> void:
	if _meta_strip == null:
		return
	_meta_strip.text = tr("UI_MAIN_MENU_META_FOOTNOTE")
	_meta_strip.tooltip_text = "%s\n\n%s\n\n%s\n\n%s" % [
		tr("UI_TITLE_META_STRIP_TOOLTIP"),
		GameState.localized_main_menu_teaser(),
		GameState.localized_meta_summary(),
		GameState.localized_recent_history(3),
	]


func present_from_state() -> void:
	if _entry_tween != null and _entry_tween.is_valid():
		_entry_tween.kill()
		_entry_tween = null
	if _header and _header.has_method("present"):
		_header.call("present", {
			"title_key": "UI_SCREEN_MAIN_MENU_TITLE",
			"show_run_stats": false,
			"title_tooltip_key": "UI_HEADER_MODE_MINIMAL",
			"show_tw": true,
			"tw_balance": GameState.get_tw_balance(),
		})
	if _hero_head:
		_hero_head.text = tr("UI_MAIN_MENU_HERO_HEAD")
	if _hero_teaser:
		_hero_teaser.text = GameState.localized_main_menu_teaser()
	if _hero_hint:
		_hero_hint.text = tr("UI_MAIN_MENU_HERO_HINT")
	if _version_label:
		_version_label.text = tr("UI_BUILD_VERSION_LINE") % _project_version()
	_refresh_meta_strip()
	_refresh_resume_state()


## Nach Screen-Transition (signal UiTransitionManager.transition_finished → main_menu).
func play_entry_motion() -> void:
	if _entry_tween != null and _entry_tween.is_valid():
		_entry_tween.kill()
	var items: Array[CanvasItem] = []
	items.append(_header as CanvasItem)
	var hero: Node = get_node_or_null("SafeArea/Layout/HeroFrame")
	if hero is CanvasItem:
		items.append(hero as CanvasItem)
	items.append(_meta_strip as CanvasItem)
	for c in _actions.get_children():
		if c is CanvasItem:
			items.append(c as CanvasItem)
	var footer_row := get_node_or_null("SafeArea/Layout/FooterRow")
	if footer_row is CanvasItem:
		items.append(footer_row as CanvasItem)
	_entry_tween = UiTweenHelpers.stagger_fade_in_canvas_items(
		items,
		self,
		UiMotion.MS_NORMAL,
		UiMotion.STAGGER_MS_HERO
	)


func _refresh_resume_state(_unused: bool = false) -> void:
	if _continue == null:
		return
	var has_resume := RunState.has_resume_snapshot()
	_continue.disabled = not has_resume
	_continue.tooltip_text = (
		tr("UI_MAIN_MENU_CONTINUE_READY")
		if has_resume
		else tr("UI_MAIN_MENU_CONTINUE_DISABLED")
	)


func _project_version() -> String:
	var version := str(ProjectSettings.get_setting("application/config/version", "dev")).strip_edges()
	return version if not version.is_empty() else "dev"
