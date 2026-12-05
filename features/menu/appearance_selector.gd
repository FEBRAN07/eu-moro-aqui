extends PanelContainer
@onready var portrait: TextureRect = %Portrait
@onready var counter: Label = %AppearanceCounter
@onready var previous: Button = %PreviousAppearance
@onready var next: Button = %NextAppearance

func _ready() -> void:
	previous.pressed.connect(func() -> void: CharacterSelection.step(-1))
	next.pressed.connect(func() -> void: CharacterSelection.step(1))
	CharacterSelection.appearance_changed.connect(_refresh)
	_refresh(CharacterSelection.get_frames())

func _refresh(frames: SpriteFrames) -> void:
	portrait.texture = frames.get_frame_texture(&"idle", 0)
	counter.text = "%d / %d" % [CharacterSelection.selected_index + 1, CharacterSelection.count()]

func _input(event: InputEvent) -> void:
	if not previous.has_focus() and not next.has_focus():
		return
	if event.is_action_pressed(&"ui_left"):
		CharacterSelection.step(-1)
		get_viewport().set_input_as_handled()
	elif event.is_action_pressed(&"ui_right"):
		CharacterSelection.step(1)
		get_viewport().set_input_as_handled()
