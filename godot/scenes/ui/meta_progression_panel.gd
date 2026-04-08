extends Control
signal closed()

@onready var _title: Label = $Panel/Margin/VBox/Title
@onready var _history_title: Label = $Panel/Margin/VBox/HistoryTitle
@onready var _summary: RichTextLabel = $Panel/Margin/VBox/Summary
@onready var _history: RichTextLabel = $Panel/Margin/VBox/History
@onready var _close: Button = $Panel/Margin/VBox/Close


func _ready() -> void:
	_title.text = tr("UI_META_TITLE")
	_history_title.text = tr("UI_META_HISTORY_TITLE")
	_close.text = tr("UI_META_CLOSE")
	_close.pressed.connect(func() -> void: closed.emit())


func present() -> void:
	var reward := GameState.get_last_run_reward_breakdown()
	var reward_line := tr("UI_META_LAST_RUN_TW") % int(reward.get("total_tw", 0))
	_summary.text = "%s\n%s\n%s" % [GameState.localized_meta_summary(), GameState.localized_unlock_summary(), reward_line]
	_history.text = GameState.localized_recent_history(6)
	_close.grab_focus()


func _unhandled_input(event: InputEvent) -> void:
	if not visible:
		return
	if event.is_action_pressed(&"ui_cancel"):
		get_viewport().set_input_as_handled()
		closed.emit()
