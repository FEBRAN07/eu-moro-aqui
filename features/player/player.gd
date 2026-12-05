extends CharacterBody2D
class_name EMAPlayer

signal interaction_requested
signal interaction_hint_changed(text: String)
@export var speed := 280.0
@export var walk_bounds := Rect2(20, 100, 980, 480):
	set(value):
		walk_bounds = value
		if is_node_ready():
			cancel_navigation()
			navigation.invalidate()
@onready var controls: EMAPlayerInput = %PlayerInput
@onready var prompt: Label = %Prompt
@onready var anim: AnimatedSprite2D = %AnimatedSprite2D
@onready var navigation: EMATouchNavigation = %TouchNavigation
var _pending_touch := false
var _touch_target := Vector2.ZERO

func _ready() -> void:
	controls.interaction_requested.connect(request_interaction)
	controls.move_target_requested.connect(_request_touch_move)
	controls.movement_cancelled.connect(cancel_navigation)
	CharacterSelection.appearance_changed.connect(_apply_appearance)
	_apply_appearance(CharacterSelection.get_frames())
	_update_animation()

func _apply_appearance(frames: SpriteFrames) -> void:
	anim.sprite_frames = frames
	_update_animation()

func set_enabled(value: bool) -> void:
	controls.enabled = value
	if not value:
		cancel_navigation()
		velocity = Vector2.ZERO
		prompt.hide()
		_update_animation()

func set_prompt(text: String) -> void:
	var touch := controls.touch_used or DisplayServer.is_touchscreen_available() or OS.has_feature("mobile")
	prompt.text = text if touch else "[E] " + text
	prompt.visible = not text.is_empty() and controls.enabled
	interaction_hint_changed.emit(text)

func request_interaction() -> void:
	if controls.enabled:
		cancel_navigation()
		interaction_requested.emit()

func cancel_navigation() -> void:
	_pending_touch = false
	controls.cancel_touch()
	navigation.clear()

func _request_touch_move(screen_position: Vector2) -> void:
	_touch_target = get_canvas_transform().affine_inverse() * screen_position
	_pending_touch = true

func _notification(what: int) -> void:
	if is_node_ready() and what in [NOTIFICATION_APPLICATION_FOCUS_OUT, NOTIFICATION_APPLICATION_PAUSED]:
		cancel_navigation()

func _physics_process(delta: float) -> void:
	if _pending_touch and controls.enabled:
		_pending_touch = false
		var parent_2d := get_parent() as Node2D
		var bounds := parent_2d.global_transform * walk_bounds if parent_2d else walk_bounds
		navigation.set_destination(_touch_target, bounds)
	var keyboard := controls.direction()
	if not keyboard.is_zero_approx():
		cancel_navigation()
	velocity = keyboard * speed
	if controls.enabled and keyboard.is_zero_approx():
		velocity = navigation.get_velocity(speed, delta)
	var previous := global_position
	move_and_slide()
	position = position.clamp(walk_bounds.position, walk_bounds.end)
	navigation.check_progress(previous, delta)
	_update_animation()

func _update_animation() -> void:
	if anim == null:
		return

	if not is_zero_approx(velocity.x):
		anim.flip_h = velocity.x > 0.0

	if velocity.length() > 1.0:
		if anim.animation != &"walk" or not anim.is_playing():
			anim.play(&"walk")
	else:
		if anim.animation != &"idle" or not anim.is_playing():
			anim.play(&"idle")
