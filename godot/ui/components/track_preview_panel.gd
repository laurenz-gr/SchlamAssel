extends PanelContainer
class_name UiTrackPreviewPanel

@onready var _title: Label = $Margin/Layout/Title
@onready var _desc: Label = $Margin/Layout/Desc
@onready var _tags: HBoxContainer = $Margin/Layout/Tags


func present(track: TrackData, race_index: int = 0) -> void:
	if track == null:
		_title.text = tr("UI_TRACK_UNKNOWN")
		_desc.text = ""
		for c in _tags.get_children():
			c.queue_free()
		return
	_title.text = track.localized_name()
	var spread_hint := OddsCalculator.track_preview_odds_spread_hint_line(race_index)
	_desc.text = "%s\n%s%s" % [
		track.localized_description(),
		OddsCalculator.track_preview_secondary_line(track),
		spread_hint
	]
	for c in _tags.get_children():
		c.queue_free()
	_add_tag(tr(OddsCalculator.track_surface_tag_key(track)))
	_add_tag(tr(OddsCalculator.track_humidity_tag_key(track)))


func _add_tag(text: String) -> void:
	var l := Label.new()
	l.text = text
	l.add_theme_font_size_override("font_size", 11)
	l.add_theme_color_override("font_color", Color(0.85, 0.9, 0.95, 1))
	_tags.add_child(l)
