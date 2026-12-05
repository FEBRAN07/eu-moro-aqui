extends Node
class_name EMAPlayerInput

signal interaction_requested
signal move_target_requested(screen_position: Vector2)
signal movement_cancelled
var enabled := true:
	set(value):
		enabled = value
		if not value:
			cancel_touch()
var touch_used := false
var _finger := -1

func cancel_touch() -> void:
	_finger = -1

func direction() -> Vector2:
	return Input.get_vector(&"move_left", &"move_right", &"move_up", &"move_down") if enabled else Vector2.ZERO

func _unhandled_input(event: InputEvent) -> void:
	if not enabled:
		return
	if event is InputEventScreenTouch:
		if event.canceled and event.index == _finger:
			cancel_touch()
			movement_cancelled.emit()
		elif event.pressed and (_finger == -1 or _finger == event.index):
			_finger = event.index
			touch_used = true
			move_target_requested.emit(event.position)
		elif not event.pressed and event.index == _finger:
			cancel_touch()
		get_viewport().set_input_as_handled()
		return
	if event is InputEventScreenDrag:
		if event.index == _finger:
			move_target_requested.emit(event.position)
			get_viewport().set_input_as_handled()
		return
	# Android emulates mouse events for GUI buttons. They must not also
	# activate gameplay interactions when a finger only selects a destination.
	if event is InputEventMouseButton and event.device == InputEvent.DEVICE_ID_EMULATION:
		return
	if enabled and event.is_action_pressed(&"interact") and not event.is_echo():
		interaction_requested.emit()
		get_viewport().set_input_as_handled()
