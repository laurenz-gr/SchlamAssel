extends PanelContainer
class_name UiFinishSummaryCard

@onready var _winner_line: Label = $Margin/Layout/WinnerLine
@onready var _your_line: Label = $Margin/Layout/YourPickLine
@onready var _payout_line: Label = $Margin/Layout/PayoutLine


func present(data: Dictionary) -> void:
	var winner := str(data.get("winner_name", "—"))
	var your := str(data.get("your_pick_name", "—"))
	var rank_txt := str(data.get("your_rank_text", ""))
	var payout_txt := str(data.get("payout_summary", ""))
	_winner_line.text = tr("UI_FINISH_WINNER_LINE") % winner
	_your_line.text = tr("UI_FINISH_YOUR_LINE") % [your, rank_txt]
	_payout_line.text = payout_txt
