extends Control
class_name UiRaceScreen

signal race_completed(order: Array[int])
signal race_event_kind(kind: String)
signal race_rank_changed(rank_human: int)
signal race_log_line(line: String)

const LOG_COLOR_DEFAULT := "#d7dde6"
const LOG_COLOR_ANNOUNCE := "#9fc5ff"
const LOG_COLOR_DROP := "#66d4ff"
const LOG_COLOR_HEAT := "#ff9a66"
const LOG_COLOR_GRAVEL := "#d5c4a1"
const LOG_COLOR_FOOD := "#93db8f"
const LOG_COLOR_PACK := "#f6c2ff"
const LOG_COLOR_DRAFT := "#7ef2c0"
const _MID_EVENT_ANNOUNCE_KEYS := [
	"EVENT_ANNOUNCE_DROP",
	"EVENT_ANNOUNCE_HEAT",
	"EVENT_ANNOUNCE_GRAVEL",
	"EVENT_ANNOUNCE_FOOD",
	"EVENT_ANNOUNCE_PACK",
	"EVENT_ANNOUNCE_DRAFT",
]

var _log_entries: Array[String] = []

@onready var _header: Control = $SafeArea/Layout/HeaderBar
@onready var _legend_flow: HFlowContainer = $SafeArea/Layout/RaceLegendBar/LegendMargin/LegendVBox/LegendFlow
@onready var _legend_title: Label = $SafeArea/Layout/RaceLegendBar/LegendMargin/LegendVBox/LegendTitle
@onready var _status: Control = $SafeArea/Layout/Overlay/StatusRow/RaceStatusChip
@onready var _event_feed: PanelContainer = $SafeArea/Layout/Overlay/RaceEventFeed
@onready var _log: RichTextLabel = $SafeArea/Layout/Overlay/RaceEventFeed/Margin/RichText
@onready var _footer: Control = $SafeArea/Layout/FooterActionBar
@onready var _race_scene: Control = $SafeArea/Layout/RaceViewport/RaceScene

var _feed_flash_tween: Tween
var _last_reported_rank: int = -1
var _countdown_timer: Timer
var _countdown_ticks_remaining: int = 0
var _countdown_race_scene: CanvasItem


func _ready() -> void:
	if _legend_title:
		_legend_title.text = tr("UI_RACE_LEGEND_TITLE")
	_footer.call("present", {
		"primary_key": "UI_ACTION_SIM_RUNNING",
		"secondary_key": "UI_ACTION_BACK",
		"primary_disabled": true,
	})
	_log.tooltip_text = tr("UI_TOOLTIP_RACE_LOG")
	if _race_scene.has_method("set_announcement_sink"):
		_race_scene.call("set_announcement_sink", Callable(self, "_on_race_announcement"))
	if _race_scene.has_signal("race_event_kind"):
		_race_scene.connect("race_event_kind", Callable(self, "_on_race_event_kind"))
	if _race_scene.has_signal("player_rank_updated"):
		_race_scene.connect("player_rank_updated", Callable(self, "_on_player_rank_updated"))
	if _race_scene.has_signal("race_completed"):
		_race_scene.connect("race_completed", Callable(self, "_on_race_completed"))
	_event_feed.resized.connect(_on_event_feed_resized)
	_on_event_feed_resized()
	present_from_state()


func _exit_tree() -> void:
	_stop_countdown()


func _clear_race_legend() -> void:
	if _legend_flow == null:
		return
	for c in _legend_flow.get_children():
		c.queue_free()


func _build_race_legend(assels: Array[AsselData], player_idx: int) -> void:
	_clear_race_legend()
	if _legend_flow == null or assels.is_empty():
		return
	for i in assels.size():
		var a: AsselData = assels[i]
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 6)
		var swatch := ColorRect.new()
		swatch.custom_minimum_size = Vector2(10, 22)
		swatch.color = a.portrait_color
		row.add_child(swatch)
		var icon := TextureRect.new()
		icon.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		icon.custom_minimum_size = Vector2(26, 26)
		icon.expand_mode = TextureRect.EXPAND_FIT_WIDTH_PROPORTIONAL
		icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		var tex: Texture2D = GameAssetPaths.load_texture(GameAssetPaths.assel_texture_path(a.resolve_sprite_id(), "idle"))
		icon.texture = tex
		row.add_child(icon)
		var lab := Label.new()
		lab.text = a.localized_name()
		if i == player_idx:
			lab.text = "%s %s" % [tr("UI_RACE_YOUR_ASSEL_MARK"), lab.text]
		lab.add_theme_font_size_override("font_size", 13)
		row.add_child(lab)
		_legend_flow.add_child(row)


func _on_event_feed_resized() -> void:
	_event_feed.pivot_offset = _event_feed.size * 0.5


func _reset_event_feed_motion() -> void:
	if _feed_flash_tween != null and _feed_flash_tween.is_valid():
		_feed_flash_tween.kill()
	_feed_flash_tween = null
	_event_feed.scale = Vector2.ONE
	_event_feed.modulate = Color(1, 1, 1, 1)


func _flash_event_feed_on_new_line() -> void:
	if UiMotion.reduced_motion():
		return
	_event_feed.pivot_offset = _event_feed.size * 0.5
	if _feed_flash_tween != null and _feed_flash_tween.is_valid():
		_feed_flash_tween.kill()
	_feed_flash_tween = create_tween()
	_feed_flash_tween.tween_property(
		_event_feed, "scale", Vector2.ONE * 1.018, UiMotion.ms(UiMotion.MS_ULTRA_FAST)
	).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	_feed_flash_tween.tween_property(_event_feed, "scale", Vector2.ONE, UiMotion.ms(UiMotion.MS_FAST)).set_trans(Tween.TRANS_QUAD).set_ease(
		Tween.EASE_OUT
	)


func present_from_state() -> void:
	_reset_event_feed_motion()
	_clear_race_legend()
	_header.call("present", {
		"title_key": "UI_SCREEN_RACE_TITLE",
		"budget": RunState.budget,
		"race_index": RunState.current_race_index + 1,
		"race_total": RunState.RACES_PER_RUN,
		"show_tw": true,
		"tw_balance": GameState.get_tw_balance(),
	})
	set_status_text(tr("UI_RACE_STATUS_RUNNING"))
	set_log_lines(RunState.last_race_event_log)


func start_visual_race(assels: Array[AsselData], track: TrackData, run_state: RunState, player_idx: int, race_seed: int = 0) -> void:
	_last_reported_rank = -1
	_stop_countdown()
	_reset_event_feed_motion()
	_build_race_legend(assels, player_idx)
	set_status_text(tr("UI_RACE_STATUS_RUNNING"))
	set_log_lines(RunState.last_race_event_log)
	if _race_scene.has_method("prepare"):
		_race_scene.call("prepare", assels, track, run_state, player_idx, race_seed)
	if _race_scene.has_method("enter_countdown_phase"):
		_race_scene.call("enter_countdown_phase")
	_start_countdown(_race_scene as CanvasItem)


func _start_countdown(race_canvas: CanvasItem) -> void:
	_countdown_race_scene = race_canvas
	_countdown_ticks_remaining = 3
	_advance_countdown()


func _advance_countdown() -> void:
	if _countdown_ticks_remaining <= 0:
		RacePresentation.play_go_and_start_ambience(_countdown_race_scene)
		if _race_scene.has_method("start_race"):
			_race_scene.call("start_race")
		_stop_countdown()
		return
	RacePresentation.play_countdown_tick()
	_countdown_ticks_remaining -= 1
	_countdown_timer = Timer.new()
	_countdown_timer.one_shot = true
	_countdown_timer.wait_time = 0.38
	add_child(_countdown_timer)
	_countdown_timer.timeout.connect(_on_countdown_timeout)
	_countdown_timer.start()


func _on_countdown_timeout() -> void:
	if is_instance_valid(_countdown_timer):
		_countdown_timer.queue_free()
	_countdown_timer = null
	_advance_countdown()


func _stop_countdown() -> void:
	_countdown_ticks_remaining = 0
	_countdown_race_scene = null
	if is_instance_valid(_countdown_timer):
		_countdown_timer.stop()
		_countdown_timer.queue_free()
	_countdown_timer = null


func set_status_text(text: String) -> void:
	_status.call("present", {"title": text})


func set_log_lines(lines: PackedStringArray) -> void:
	_log_entries.clear()
	if lines.is_empty():
		_log.text = tr("UI_RACE_LOG_EMPTY")
		return
	for line in lines:
		_append_styled_line(str(line), LOG_COLOR_DEFAULT)
	_render_log_entries()


func append_log_line(line: String) -> void:
	_append_styled_line(line, LOG_COLOR_DEFAULT)
	_render_log_entries()
	_flash_event_feed_on_new_line()


func _append_styled_line(line: String, color_hex: String) -> void:
	if line.strip_edges().is_empty():
		return
	var safe := _bbcode_escape(line)
	_log_entries.append("[color=%s]%s[/color]" % [color_hex, safe])
	if _log_entries.size() > 4:
		_log_entries = _log_entries.slice(_log_entries.size() - 4, _log_entries.size())


func _render_log_entries() -> void:
	if _log_entries.is_empty():
		_log.text = tr("UI_RACE_LOG_EMPTY")
	else:
		_log.text = "\n".join(_log_entries)


func _bbcode_escape(value: String) -> String:
	return value.replace("[", "\\[").replace("]", "\\]")


func _on_race_announcement(text: String) -> void:
	if _is_mid_event_announcement_text(text):
		return
	_append_styled_line(text, LOG_COLOR_ANNOUNCE)
	_render_log_entries()
	_flash_event_feed_on_new_line()
	race_log_line.emit(text)


func _on_race_event_kind(kind: String) -> void:
	RacePresentation.on_mid_event(kind, _race_scene as CanvasItem)
	var label := _event_kind_label(kind)
	var line := tr("UI_RACE_EVENT_KIND") % label
	_append_styled_line(line, _event_kind_color(kind))
	_render_log_entries()
	race_event_kind.emit(kind)
	race_log_line.emit(line)


func _is_mid_event_announcement_text(text: String) -> bool:
	for key in _MID_EVENT_ANNOUNCE_KEYS:
		if text == tr(key):
			return true
	return false


func _event_kind_label(kind: String) -> String:
	match kind:
		"drop":
			return tr("UI_RACE_TRIGGER_DROP")
		"heat":
			return tr("UI_RACE_TRIGGER_HEAT")
		"gravel":
			return tr("UI_RACE_TRIGGER_GRAVEL")
		"food":
			return tr("UI_RACE_TRIGGER_FOOD")
		"pack":
			return tr("UI_RACE_TRIGGER_PACK")
		"draft":
			return tr("UI_RACE_TRIGGER_DRAFT")
		_:
			return kind


func _event_kind_color(kind: String) -> String:
	match kind:
		"drop":
			return LOG_COLOR_DROP
		"heat":
			return LOG_COLOR_HEAT
		"gravel":
			return LOG_COLOR_GRAVEL
		"food":
			return LOG_COLOR_FOOD
		"pack":
			return LOG_COLOR_PACK
		"draft":
			return LOG_COLOR_DRAFT
		_:
			return LOG_COLOR_DEFAULT


func _on_player_rank_updated(rank_human: int) -> void:
	var previous_rank := _last_reported_rank
	if previous_rank >= 0:
		RacePresentation.on_rank_change(_last_reported_rank, rank_human)
	_last_reported_rank = rank_human
	if previous_rank < 0 or RacePresentation.is_notable_rank_change(previous_rank, rank_human):
		set_status_text(tr("UI_RACE_STATUS_LIVE") % rank_human)
	race_rank_changed.emit(rank_human)


func _on_race_completed(order: Array[int]) -> void:
	RacePresentation.on_finish_line()
	if _race_scene.has_method("checkpoint_leader_idx"):
		RunState.last_checkpoint_leader = int(_race_scene.call("checkpoint_leader_idx"))
	if _race_scene.has_method("mid_event_trigger_count"):
		RunState.last_race_event_count = int(_race_scene.call("mid_event_trigger_count"))
	race_completed.emit(order)
