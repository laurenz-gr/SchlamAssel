extends PanelContainer
class_name UiHeaderBar

signal action_requested(payload: Dictionary)

@onready var _title: Label = $Margin/Layout/Title
@onready var _budget_chip: PanelContainer = $Margin/Layout/BudgetChip
@onready var _race_chip: PanelContainer = $Margin/Layout/RaceChip
@onready var _tw_chip: PanelContainer = $Margin/Layout/TwChip
@onready var _budget: Label = $Margin/Layout/BudgetChip/Margin/BudgetLabel
@onready var _race: Label = $Margin/Layout/RaceChip/Margin/RaceLabel
@onready var _tw: Label = $Margin/Layout/TwChip/Margin/TwLabel


func present(data: Dictionary) -> void:
	theme_type_variation = &"BannerHeader"
	var title_key: String = str(data.get("title_key", ""))
	_title.text = tr(title_key) if title_key != "" else str(data.get("title", ""))
	if data.has("title_tooltip_key"):
		_title.tooltip_text = tr(str(data["title_tooltip_key"]))
	elif data.has("title_tooltip"):
		_title.tooltip_text = str(data["title_tooltip"])
	else:
		_title.tooltip_text = ""
	var show_run_stats: bool = bool(data.get("show_run_stats", true))
	_budget_chip.visible = show_run_stats
	_race_chip.visible = show_run_stats
	if show_run_stats:
		var budget_value: int = int(data.get("budget", RunState.budget))
		_budget.text = "%s: %d" % [tr("UI_LABEL_BUDGET"), budget_value]
		var race_index: int = int(data.get("race_index", 1))
		var race_total: int = int(data.get("race_total", RunState.RACES_PER_RUN))
		_race.text = "%s %d/%d" % [tr("UI_LABEL_RACE"), race_index, race_total]
	var show_tw: bool = bool(data.get("show_tw", show_run_stats))
	_tw_chip.visible = show_tw
	if show_tw:
		var tw_bal: int = int(data.get("tw_balance", GameState.get_tw_balance()))
		_tw.text = tr("UI_HEADER_TW_SHORT") % tw_bal


func emit_action() -> void:
	action_requested.emit({"id": "header_bar", "node": self})
