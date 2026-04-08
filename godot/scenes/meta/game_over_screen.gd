extends Control


func _ready() -> void:
	var title := $VBox/Title
	var body := $VBox/Body
	if RunState.end_screen_won:
		title.text = tr("END_TITLE_VICTORY")
	else:
		title.text = tr("END_TITLE_GAME_OVER")
	var boss_extra := ""
	if RunState.last_race_ended_as_boss:
		boss_extra = "\n\n" + tr("END_BOSS_PHASES_RECAP")
	body.text = "%s\n\n%s\n%s%s" % [
		RunState.end_screen_reason,
		tr("END_BUDGET_LEFT") % RunState.budget,
		GameState.localized_recent_history(3),
		boss_extra
	]


func _on_menu_pressed() -> void:
	get_tree().change_scene_to_file("res://scenes/meta/title_screen.tscn")
