extends Control
signal choice_picked(choice_id: String)

@onready var _title: Label = $VBox/Title
@onready var _summary: Label = $VBox/Summary
@onready var _btn_sprint: Button = $VBox/Choices/Sprint
@onready var _btn_corners: Button = $VBox/Choices/Corners
@onready var _btn_stamina: Button = $VBox/Choices/Stamina


func _ready() -> void:
	_btn_sprint.tooltip_text = tr("TOOLTIP_STABLE_SPRINT")
	_btn_corners.tooltip_text = tr("TOOLTIP_STABLE_CORNERS")
	_btn_stamina.tooltip_text = tr("TOOLTIP_STABLE_STAMINA")
	_btn_sprint.pressed.connect(_emit_choice.bind("sprint"))
	_btn_corners.pressed.connect(_emit_choice.bind("corners"))
	_btn_stamina.pressed.connect(_emit_choice.bind("stamina"))


func present(assel: AsselData, summary: String) -> void:
	if AudioManager.has_event("stable.gate.open"):
		AudioManager.play_event("stable.gate.open", {"volume_db": -6.0})
	_title.text = tr("UI_STABLE_TITLE_WITH_NAME") % assel.localized_name()
	_summary.text = summary


func _emit_choice(choice_id: String) -> void:
	if AudioManager.has_event("stable.gate.close"):
		AudioManager.play_event("stable.gate.close", {"volume_db": -6.0})
	choice_picked.emit(choice_id)
