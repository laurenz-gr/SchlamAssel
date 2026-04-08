extends Control
signal acknowledged()

@onready var _title: Label = $Margin/VBox/Title
@onready var _outcome: Label = $Margin/VBox/Outcome
@onready var _summary_title: Label = $Margin/VBox/Split/Left/SummaryTitle
@onready var _events_title: Label = $Margin/VBox/Split/Left/EventsTitle
@onready var _why_title: Label = $Margin/VBox/Split/Right/WhyTitle
@onready var _summary: RichTextLabel = $Margin/VBox/Split/Left/SummaryText
@onready var _events: RichTextLabel = $Margin/VBox/Split/Left/EventsText
@onready var _why: RichTextLabel = $Margin/VBox/Split/Right/WhyText
@onready var _btn: Button = $Margin/VBox/Button


func _ready() -> void:
	_title.text = tr("RESULT_TITLE")
	_summary_title.text = tr("UI_RESULT_SECTION_WHAT")
	_events_title.text = tr("UI_RESULT_SECTION_EVENTS")
	_why_title.text = tr("UI_RESULT_SECTION_WHY")
	_btn.text = tr("UI_CONTINUE")
	_btn.tooltip_text = tr("TOOLTIP_RESULT_CONTINUE")
	_btn.pressed.connect(func(): acknowledged.emit())


func present(bbcode: String) -> void:
	# Backward-compatible fallback if caller still passes one large block.
	_title.text = tr("RESULT_TITLE")
	_outcome.text = ""
	_summary.text = bbcode
	_events.text = ""
	_why.text = ""


func present_data(payload: Dictionary) -> void:
	_title.text = str(payload.get("title", tr("RESULT_TITLE")))
	_outcome.text = str(payload.get("outcome", ""))
	_summary.text = str(payload.get("summary", ""))
	_events.text = str(payload.get("events", ""))
	_why.text = str(payload.get("why", ""))
