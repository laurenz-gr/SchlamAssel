extends Control
class_name UiResultScreen

signal continue_requested

@onready var _header: Control = $SafeArea/Layout/HeaderBar
@onready var _result_scroll: ScrollContainer = $SafeArea/Layout/ResultScroll
@onready var _finish: Control = $SafeArea/Layout/ResultScroll/ScrollInner/FinishSummaryCard
@onready var _outcome: Label = $SafeArea/Layout/ResultScroll/ScrollInner/Outcome
@onready var _summary_one: Label = $SafeArea/Layout/ResultScroll/ScrollInner/SummaryOneLine
@onready var _summary_title: Label = $SafeArea/Layout/ResultScroll/ScrollInner/ExplainRows/SummaryTitle
@onready var _summary_rt: RichTextLabel = $SafeArea/Layout/ResultScroll/ScrollInner/ExplainRows/SummaryText
@onready var _why_title: Label = $SafeArea/Layout/ResultScroll/ScrollInner/ExplainRows/WhyTitle
@onready var _why_rt: RichTextLabel = $SafeArea/Layout/ResultScroll/ScrollInner/ExplainRows/WhyText
@onready var _explain_rows: VBoxContainer = $SafeArea/Layout/ResultScroll/ScrollInner/ExplainRows
@onready var _footer: UiFooterActionBar = $SafeArea/Layout/Footer/ActionFooter
@onready var _footer_row: Control = $SafeArea/Layout/Footer

var _entry_tween: Tween
## Standard zu: Fokus auf Headline, Finish-Karte und eine Zeile — Details erst auf Tap.
var _details_expanded: bool = false
var _why_short: String = ""
var _why_full: String = ""


func _ready() -> void:
	get_viewport().size_changed.connect(_apply_result_scroll)
	_apply_result_scroll()
	_summary_title.text = tr("UI_RESULT_SECTION_WHAT")
	_why_title.text = tr("UI_RESULT_SECTION_WHY")
	_footer.primary_pressed.connect(func(_payload: Dictionary): continue_requested.emit())
	_footer.secondary_pressed.connect(_on_toggle_details)
	var loss := tr("UI_RESULT_REASON_LOSS")
	present_payload({
		"player_won": false,
		"budget_after": RunState.budget,
		"summary_bb": tr("UI_RESULT_EMPTY"),
		"summary_one_line": "",
		"why_bb": loss,
		"why_bb_short": loss,
		"why_bb_full": loss,
	})


func _apply_result_scroll() -> void:
	if _result_scroll:
		_result_scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_AUTO


func present_payload(payload: Dictionary) -> void:
	if _entry_tween != null and _entry_tween.is_valid():
		_entry_tween.kill()
		_entry_tween = null
	var player_won: bool = bool(payload.get("player_won", false))
	var budget_after: int = int(payload.get("budget_after", RunState.budget))
	var summary_bb := str(payload.get("summary_bb", ""))
	var why_fallback := str(payload.get("why_bb", ""))
	if summary_bb.is_empty():
		summary_bb = str(payload.get("summary", tr("UI_RESULT_EMPTY")))
	if why_fallback.is_empty():
		why_fallback = str(payload.get("reason", tr("UI_RESULT_REASON_LOSS")))
	_why_full = str(payload.get("why_bb_full", why_fallback))
	if _why_full.is_empty():
		_why_full = why_fallback
	_why_short = str(payload.get("why_bb_short", ""))
	if _why_short.is_empty():
		_why_short = _why_full
	_header.call("present", {
		"title_key": "UI_SCREEN_RESULT_TITLE",
		"budget": budget_after,
		"race_index": RunState.current_race_index + 1,
		"race_total": RunState.RACES_PER_RUN,
		"show_tw": true,
		"tw_balance": GameState.get_tw_balance(),
	})
	var fs: Variant = payload.get("finish_summary", {})
	if fs is Dictionary and not (fs as Dictionary).is_empty():
		_finish.present(fs as Dictionary)
	else:
		_finish.present({
			"winner_name": "—",
			"your_pick_name": "—",
			"your_rank_text": "",
			"payout_summary": "",
		})
	_outcome.text = tr("UI_RESULT_WIN") if player_won else tr("UI_RESULT_LOSS")
	var one := str(payload.get("summary_one_line", ""))
	if one.is_empty():
		one = str(payload.get("summary_one", ""))
	_summary_one.text = one
	_summary_one.visible = not one.is_empty()
	_summary_rt.text = summary_bb
	_sync_why_richtext()
	_apply_details_visibility()


## Nach Screen-Transition (UiTransitionManager.transition_finished → result).
func play_entry_motion() -> void:
	if _entry_tween != null and _entry_tween.is_valid():
		_entry_tween.kill()
	var items: Array[CanvasItem] = []
	items.append(_header as CanvasItem)
	items.append(_outcome as CanvasItem)
	items.append(_summary_one as CanvasItem)
	items.append(_finish as CanvasItem)
	items.append(_summary_title as CanvasItem)
	items.append(_summary_rt as CanvasItem)
	items.append(_why_title as CanvasItem)
	items.append(_why_rt as CanvasItem)
	items.append(_footer_row as CanvasItem)
	_entry_tween = UiTweenHelpers.stagger_fade_in_canvas_items(
		items,
		self,
		UiMotion.MS_NORMAL,
		UiMotion.STAGGER_MS_LIST
	)


func _on_toggle_details(_payload: Dictionary) -> void:
	_details_expanded = not _details_expanded
	_apply_details_visibility()


func _sync_why_richtext() -> void:
	if _why_rt == null:
		return
	if _details_expanded:
		_why_rt.text = _why_full
	else:
		_why_rt.text = _why_short


func _apply_details_visibility() -> void:
	_explain_rows.visible = _details_expanded
	_sync_why_richtext()
	_footer.present({
		"primary_key": "UI_ACTION_CONTINUE",
		"secondary_hidden": false,
		"secondary_key": "UI_ACTION_DETAILS_LESS" if _details_expanded else "UI_ACTION_DETAILS_MORE",
		"primary_disabled": false
	})
