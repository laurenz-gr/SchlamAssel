class_name UiMotionDebug
extends Node
## Optional: unter einem CanvasLayer aktivieren; loggt Preset-Aufrufe und Transition-Zeiten.

@export var log_transitions: bool = false

var _last_log_ms: int = 0


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS


func log_preset(name: String) -> void:
	if not log_transitions:
		return
	var now := Time.get_ticks_msec()
	print("[UiMotion] %s (+ %d ms)" % [name, now - _last_log_ms])
	_last_log_ms = now
