extends Control
class_name UiRunNodeSelectScreen

signal node_confirmed(node_dict: Dictionary)

@onready var _panel: RunNodeSelectPanel = $SafeArea/VBox/RunNodeSelectPanel
@onready var _header: Control = $SafeArea/VBox/HeaderBar

var _entry_tween: Tween


func _ready() -> void:
	_panel.node_confirmed.connect(_on_panel_node_confirmed)


func present() -> void:
	RunState.ensure_run_nodes_for_branch()
	if _header and _header.has_method("present"):
		_header.call("present", {
			"title_key": "UI_RUN_NODE_SELECT_TITLE",
			"budget": RunState.budget,
			"race_index": RunState.current_race_index + 1,
			"race_total": RunState.RACES_PER_RUN,
			"show_tw": true,
			"tw_balance": GameState.get_tw_balance(),
		})
	_panel.present(RunState.run_nodes)


func play_entry_motion() -> void:
	if _entry_tween != null and _entry_tween.is_valid():
		_entry_tween.kill()
		_entry_tween = null
	_entry_tween = UiTweenHelpers.stagger_fade_in_canvas_items(
		[_header as CanvasItem, _panel as CanvasItem],
		self,
		UiMotion.MS_NORMAL,
		0
	)


func _on_panel_node_confirmed(node: Dictionary) -> void:
	node_confirmed.emit(node.duplicate(true))
