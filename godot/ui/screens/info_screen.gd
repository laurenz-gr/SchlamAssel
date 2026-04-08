extends Control
class_name UiInfoScreen

signal close_requested

@onready var _header: Control = $SafeArea/Layout/HeaderBar
@onready var _title: Label = $SafeArea/Layout/InfoCard/Margin/Layout/Title
@onready var _body: RichTextLabel = $SafeArea/Layout/InfoCard/Margin/Layout/Body
@onready var _footer: UiFooterActionBar = $SafeArea/Layout/Footer/FooterActionBar
@onready var _footer_row: Control = $SafeArea/Layout/Footer

var _entry_tween: Tween


func _ready() -> void:
	_footer.present({"primary_key": "UI_ACTION_BACK", "secondary_hidden": true, "primary_disabled": false})
	_footer.primary_pressed.connect(func(_payload: Dictionary) -> void: close_requested.emit())
	present_from_state()


func present_from_state() -> void:
	if _entry_tween != null and _entry_tween.is_valid():
		_entry_tween.kill()
		_entry_tween = null
	_header.call("present", {
		"title_key": "UI_SCREEN_INFO_TITLE",
		"show_run_stats": false,
		"title_tooltip_key": "UI_HEADER_MODE_MINIMAL",
		"show_tw": true,
		"tw_balance": GameState.get_tw_balance(),
	})
	_title.text = tr("UI_INFO_CARD_TITLE")
	_body.text = "\n\n".join([
		tr("UI_INFO_BODY_INTRO") % _project_name(),
		tr("UI_INFO_BODY_BUILD") % [_project_version(), _engine_version()],
	])


func play_entry_motion() -> void:
	if _entry_tween != null and _entry_tween.is_valid():
		_entry_tween.kill()
	var items: Array[CanvasItem] = [
		_header as CanvasItem,
		_title as CanvasItem,
		_body as CanvasItem,
		_footer_row as CanvasItem,
	]
	_entry_tween = UiTweenHelpers.stagger_fade_in_canvas_items(
		items,
		self,
		UiMotion.MS_NORMAL,
		UiMotion.STAGGER_MS_LIST
	)


func _project_name() -> String:
	return str(ProjectSettings.get_setting("application/config/name", "SchlamAssel"))


func _project_version() -> String:
	var version := str(ProjectSettings.get_setting("application/config/version", "dev")).strip_edges()
	return version if not version.is_empty() else "dev"


func _engine_version() -> String:
	var info := Engine.get_version_info()
	return "%d.%d.%d" % [int(info.get("major", 0)), int(info.get("minor", 0)), int(info.get("patch", 0))]
