extends Control
class_name UiEndRunScreen

signal acknowledged
signal menu_requested

@onready var _header: Control = $SafeArea/Layout/HeaderBar
@onready var _title: Label = $SafeArea/Layout/Title
@onready var _body: Label = $SafeArea/Layout/Body
@onready var _tw_breakdown: RichTextLabel = $SafeArea/Layout/TwBreakdown
@onready var _footer: UiFooterActionBar = $SafeArea/Layout/Footer/FooterActionBar
@onready var _footer_row: Control = $SafeArea/Layout/Footer

var _entry_tween: Tween


func _ready() -> void:
	_footer.present({
		"primary_key": "UI_ACTION_META",
		"secondary_key": "UI_ACTION_MAIN_MENU",
		"primary_disabled": false,
	})
	_footer.primary_pressed.connect(func(_p: Dictionary) -> void: acknowledged.emit())
	_footer.secondary_pressed.connect(func(_p: Dictionary) -> void: menu_requested.emit())
	present(true, RunState.budget)


func present(is_victory: bool, final_budget: int) -> void:
	if _entry_tween != null and _entry_tween.is_valid():
		_entry_tween.kill()
		_entry_tween = null
	_header.call("present", {
		"title_key": "UI_SCREEN_END_RUN_TITLE",
		"budget": final_budget,
		"race_index": RunState.RACES_PER_RUN,
		"race_total": RunState.RACES_PER_RUN,
		"show_tw": true,
		"tw_balance": GameState.get_tw_balance(),
	})
	if is_victory:
		_title.text = tr("UI_END_VICTORY_TITLE")
		_body.text = tr("UI_END_VICTORY_BODY") % [final_budget]
	else:
		_title.text = tr("UI_END_DEFEAT_TITLE")
		_body.text = tr("UI_END_DEFEAT_BODY") % [final_budget]
	var bd: Dictionary = GameState.get_last_run_reward_breakdown()
	var show_bd := GameState.has_meta_unlock("auto.reward_breakdown") and not bd.is_empty()
	if show_bd:
		_tw_breakdown.visible = true
		_tw_breakdown.text = _format_tw_breakdown_bb(bd)
	else:
		_tw_breakdown.visible = false


## Nach Screen-Transition (UiTransitionManager.transition_finished → end_run).
func play_entry_motion() -> void:
	if _entry_tween != null and _entry_tween.is_valid():
		_entry_tween.kill()
	var items: Array[CanvasItem] = []
	items.append(_header as CanvasItem)
	items.append(_title as CanvasItem)
	items.append(_body as CanvasItem)
	if _tw_breakdown.visible:
		items.append(_tw_breakdown as CanvasItem)
	items.append(_footer_row as CanvasItem)
	_entry_tween = UiTweenHelpers.stagger_fade_in_canvas_items(
		items,
		self,
		UiMotion.MS_NORMAL,
		UiMotion.STAGGER_MS_LIST
	)


func _format_tw_breakdown_bb(bd: Dictionary) -> String:
	var lines: Array[String] = []
	lines.append("[b]%s[/b]" % tr("UI_END_TW_BREAKDOWN_HEADER"))
	lines.append(tr("UI_END_TW_LINE_BASE") % int(bd.get("base", 0)))
	lines.append(tr("UI_END_TW_LINE_RACES") % int(bd.get("race_component", 0)))
	lines.append(tr("UI_END_TW_LINE_BETS") % int(bd.get("bet_component", 0)))
	lines.append(tr("UI_END_TW_LINE_EVENTS") % int(bd.get("event_component", 0)))
	lines.append(tr("UI_END_TW_LINE_WIN") % int(bd.get("placement_bonus", 0)))
	var streak := int(bd.get("streak_breaker_bonus", 0))
	if streak > 0:
		lines.append(tr("UI_END_TW_LINE_STREAK") % streak)
	if bool(bd.get("minimum_floor_applied", false)):
		lines.append(tr("UI_END_TW_LINE_FLOOR"))
	lines.append("")
	lines.append(tr("UI_END_TW_LINE_TOTAL") % int(bd.get("total_tw", 0)))
	return "\n".join(lines)
