extends PanelContainer
class_name UiPreRaceRosterPanel

signal assel_selected(index: int)

const CARD_SCENE := preload("res://ui/components/assel_select_card.tscn")

@onready var _grid: GridContainer = $Margin/Scroll/Grid

var _assels: Array[AsselData] = []
var _track: TrackData
var _run: RunState
var _win_probs: PackedFloat32Array = PackedFloat32Array()


func _ready() -> void:
	_grid.columns = 2


func present(
	assels: Array[AsselData],
	selected_idx: int,
	track: TrackData,
	run: RunState,
	win_probs: PackedFloat32Array
) -> void:
	_assels = assels
	_track = track
	_run = run
	_win_probs = win_probs
	for c in _grid.get_children():
		c.queue_free()
	for i in range(assels.size()):
		var card: Control = CARD_SCENE.instantiate() as Control
		var wp: float = win_probs[i] if i < win_probs.size() else 0.15
		_grid.add_child(card)
		card.call(
			"present",
			{
				"index": i,
				"assel": assels[i],
				"selected": i == selected_idx,
				"track": track,
				"run": run,
				"win_prob": wp,
			}
		)
		card.connect("assel_selected", Callable(self, "_on_card_pick"))
	_wire_focus_grid()


func set_highlight_only(selected_idx: int) -> void:
	for c in _grid.get_children():
		if c is Control and c.has_method("get_assel_index"):
			var card: Control = c as Control
			var i: int = int(card.call("get_assel_index"))
			if i < 0 or i >= _assels.size():
				continue
			if card.has_method("set_selected_only"):
				card.call("set_selected_only", i == selected_idx)
			else:
				var wp: float = _win_probs[i] if i < _win_probs.size() else 0.15
				card.present({
					"index": i,
					"assel": _assels[i],
					"selected": i == selected_idx,
					"track": _track,
					"run": _run,
					"win_prob": wp,
				})


func _on_card_pick(idx: int) -> void:
	assel_selected.emit(idx)


func _wire_focus_grid() -> void:
	var ch: Array = _grid.get_children()
	for i in ch.size():
		var c: Control = ch[i] as Control
		if c == null:
			continue
		c.focus_mode = Control.FOCUS_ALL
		var col: int = i % _grid.columns
		var row: int = int(i / float(maxi(1, _grid.columns)))
		if col > 0:
			c.focus_neighbor_left = c.get_path_to(ch[i - 1] as Node)
		if col < _grid.columns - 1 and i + 1 < ch.size():
			c.focus_neighbor_right = c.get_path_to(ch[i + 1] as Node)
		if row > 0 and i - _grid.columns >= 0:
			c.focus_neighbor_top = c.get_path_to(ch[i - _grid.columns] as Node)
		if i + _grid.columns < ch.size():
			c.focus_neighbor_bottom = c.get_path_to(ch[i + _grid.columns] as Node)
