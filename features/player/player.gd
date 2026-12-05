extends CharacterBody2D
class_name EMAPlayer

signal interaction_requested
@export var speed := 280.0
@export var walk_bounds := Rect2(20, 100, 980, 480)
@onready var controls: EMAPlayerInput = %PlayerInput
@onready var prompt: Label = %Prompt
@onready var anim: AnimatedSprite2D = %AnimatedSprite2D

func _ready() -> void:
	controls.interaction_requested.connect(func() -> void: interaction_requested.emit())
	CharacterSelection.appearance_changed.connect(_apply_appearance)
	_apply_appearance(CharacterSelection.get_frames())
	_update_animation()

func _apply_appearance(frames: SpriteFrames) -> void:
	anim.sprite_frames = frames
	_update_animation()

func set_enabled(value: bool) -> void:
	controls.enabled = value
	if not value:
		velocity = Vector2.ZERO
		prompt.hide()
		_update_animation()

func set_prompt(text: String) -> void:
	prompt.text = "[E] " + text
	prompt.visible = not text.is_empty() and controls.enabled

func _physics_process(_delta: float) -> void:
	velocity = controls.direction() * speed
	move_and_slide()
	position = position.clamp(walk_bounds.position, walk_bounds.end)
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
