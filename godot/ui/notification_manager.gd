extends CanvasLayer
class_name NotificationManager

const TOAST_SCENE := preload("res://ui/components/notification_toast.tscn")
@onready var _stack: VBoxContainer = $ToastStack

func push_info(text_key: String, args: Array = [], duration: float = 2.8) -> void:
	_spawn_toast(text_key, args, "info", duration)

func push_success(text_key: String, args: Array = [], duration: float = 2.8) -> void:
	_spawn_toast(text_key, args, "success", duration)

func push_warning(text_key: String, args: Array = [], duration: float = 3.5) -> void:
	_spawn_toast(text_key, args, "warning", duration)

func _spawn_toast(text_key: String, args: Array, kind: String, duration: float) -> void:
	var toast := TOAST_SCENE.instantiate()
	_stack.add_child(toast)
	if toast.has_method("present"):
		toast.call("present", tr(text_key) % args if args.size() > 0 else tr(text_key), kind)
	var timer := Timer.new()
	timer.one_shot = true
	timer.wait_time = max(duration, 0.01)
	add_child(timer)
	timer.timeout.connect(func() -> void:
		if is_instance_valid(toast):
			toast.queue_free()
		if is_instance_valid(timer):
			timer.queue_free()
	)
	timer.start()
