extends CanvasLayer
class_name EMAPhaseUI
 
signal advance_requested
signal choice_selected(id: StringName)
signal interaction_requested
signal pause_requested
@export var force_touch_controls := false
enum Feedback { NEUTRAL, SUCCESS, ERROR }
@onready var hearts: Label = %Hearts
@onready var modal: PanelContainer = %Modal
@onready var heading: Label = %Heading
@onready var body: Label = %Body
@onready var next_button: Button = %NextButton
@onready var choices: HBoxContainer = %Choices
@onready var choice_buttons: Array[Button] = [%Choice1, %Choice2, %Choice3]
@onready var phase_title: Label = %PhaseTitle
@onready var objective: Label = %Objective
@onready var incorrect_sound: AudioStreamPlayer = $IncorrectSound
@onready var correct_sound: AudioStreamPlayer = $CorrectSound
@onready var interact_button: Button = %TouchInteract
@onready var commands: Label = $Root/Sidebar/Info/Controls/Content/Commands
@onready var pause_button: Button = %PauseButton
@onready var pause_menu: Node = $PauseMenu
@onready var _default_heading_color: Color = heading.get_theme_color("font_color")
var _choice_ids: Array[StringName] = []
var _touch_mode := false
var _interaction_hint := ""
 
func _ready() -> void:
	pause_button.pressed.connect(pause_menu.open_menu)
	pause_menu.opening.connect(func() -> void: pause_requested.emit())
	interact_button.pressed.connect(func() -> void: interaction_requested.emit())
	if force_touch_controls or OS.has_feature("mobile") or DisplayServer.is_touchscreen_available():
		enable_touch_controls()
	next_button.pressed.connect(func() -> void: advance_requested.emit())
	for index in choice_buttons.size():
		choice_buttons[index].pressed.connect(_select_choice.bind(index))

func enable_touch_controls() -> void:
	_touch_mode = true
	commands.text = "Toque no chão para andar.\nUse Interagir perto de pessoas e objetos."
	next_button.custom_minimum_size.y = 52.0
	_update_interact_button()

func update_interaction_hint(text: String) -> void:
	_interaction_hint = text
	_update_interact_button()

func _update_interact_button() -> void:
	interact_button.visible = _touch_mode
	interact_button.disabled = modal.visible or _interaction_hint.is_empty()
 
func configure_phase(title: String, goal: String, _instructions: String) -> void:
	phase_title.text = title
	objective.text = goal
 
func update_overview(_area_name: String, affection: int, _details: String, capacity := 2) -> void:
	# Phase controllers retain their data; the sidebar presents goal, affection and controls.
	hearts.add_theme_font_size_override("font_size", 17 if capacity > 8 else 20 if capacity > 6 else 26 if capacity > 4 else 32)
	hearts.text = "♥".repeat(clampi(affection, 0, capacity)) + "♡".repeat(maxi(0, capacity - affection))
 
func update_status(area_name: String, affection: int, _food: bool, _water: bool) -> void:
	update_overview(area_name, affection, "", 2)
 
func show_message(title: String, message: String, button_text := "Continuar", feedback: Feedback = Feedback.NEUTRAL) -> void:
	heading.add_theme_color_override("font_color", _default_heading_color)
	choices.hide()
	_choice_ids.clear()
	next_button.show()
	# Theme variations affect only this message, never the shared HUD/cutscene.
	match feedback:
		Feedback.SUCCESS:
			modal.theme_type_variation = &"SuccessMessage"
			incorrect_sound.stop()
			correct_sound.play()
		Feedback.ERROR:
			modal.theme_type_variation = &"ErrorMessage"
			correct_sound.stop()
			incorrect_sound.play()
		_:
			modal.theme_type_variation = &""
	heading.text = title
	body.text = message
	next_button.text = button_text
	modal.show()
	_update_interact_button()
 
func show_choices(title: String, message: String, options: Array[Dictionary]) -> void:
	assert(not options.is_empty() and options.size() <= choice_buttons.size())
	show_message(title, message)
	next_button.hide()
	choices.show()
	for index in choice_buttons.size():
		choice_buttons[index].visible = index < options.size()
		if index < options.size():
			_choice_ids.append(options[index]["id"])
			choice_buttons[index].text = options[index]["text"]
	choice_buttons[0].grab_focus()
 
func show_dialogue(speaker: String, message: String, button_text := "Continuar") -> void:
	show_message(speaker, message, button_text)
	_apply_dialogue_style(speaker)
 
func show_dialogue_choices(speaker: String, message: String, options: Array[Dictionary]) -> void:
	show_choices(speaker, message, options)
	_apply_dialogue_style(speaker)
 
func _apply_dialogue_style(speaker: String) -> void:
	modal.theme_type_variation = EMADialogueStyle.variation_for(speaker)
	if not modal.theme_type_variation.is_empty():
		heading.add_theme_color_override("font_color", Color.WHITE)
 
func _select_choice(index: int) -> void:
	if not modal.visible or not choices.visible or index >= _choice_ids.size():
		return
	var id := _choice_ids[index]
	hide_message()
	choice_selected.emit(id)
 
func hide_message() -> void:
	modal.hide()
	choices.hide()
	_choice_ids.clear()
	modal.theme_type_variation = &""
	_update_interact_button()
 
func _visible_choice_count() -> int:
	var count := 0
	for index in mini(_choice_ids.size(), choice_buttons.size()):
		if choice_buttons[index].visible:
			count += 1
	return count
 
func _focused_choice_index() -> int:
	var focused := get_viewport().gui_get_focus_owner()
	for index in _visible_choice_count():
		if choice_buttons[index] == focused:
			return index
	return 0
 
func _move_choice_focus(delta: int) -> void:
	var total := _visible_choice_count()
	if total <= 0:
		return
	var next_index := wrapi(_focused_choice_index() + delta, 0, total)
	choice_buttons[next_index].grab_focus()
 
func _input(event: InputEvent) -> void:
	if event is InputEventScreenTouch and event.pressed and not _touch_mode:
		enable_touch_controls()
	if not modal.visible or event.is_echo():
		return
	if choices.visible:
		# Mouse clicks belong to the buttons themselves. `interact` is also mapped to
		# the left mouse button, so without this the focused button would always win.
		if event is InputEventMouseButton:
			return
		if event is InputEventKey and event.pressed:
			match event.keycode:
				KEY_A, KEY_W, KEY_LEFT, KEY_UP:
					_move_choice_focus(-1)
					get_viewport().set_input_as_handled()
					return
				KEY_D, KEY_S, KEY_RIGHT, KEY_DOWN:
					_move_choice_focus(1)
					get_viewport().set_input_as_handled()
					return
				KEY_E, KEY_SPACE, KEY_ENTER, KEY_KP_ENTER:
					_select_choice(_focused_choice_index())
					get_viewport().set_input_as_handled()
					return
		if event.is_action_pressed(&"ui_left") or event.is_action_pressed(&"ui_up"):
			_move_choice_focus(-1)
			get_viewport().set_input_as_handled()
		elif event.is_action_pressed(&"ui_right") or event.is_action_pressed(&"ui_down"):
			_move_choice_focus(1)
			get_viewport().set_input_as_handled()
		elif event.is_action_pressed(&"ui_accept") or event.is_action_pressed(&"interact"):
			_select_choice(_focused_choice_index())
			get_viewport().set_input_as_handled()
		return
 
	if next_button.visible:
		var confirm_key := false
		if event is InputEventKey and event.pressed:
			confirm_key = event.keycode in [KEY_E, KEY_SPACE, KEY_ENTER, KEY_KP_ENTER]
		if confirm_key or event.is_action_pressed(&"advance") or event.is_action_pressed(&"interact") or event.is_action_pressed(&"restart"):
			advance_requested.emit()
			get_viewport().set_input_as_handled()
 
func _unhandled_input(event: InputEvent) -> void:
	if modal.visible and not choices.visible and not next_button.visible and not event.is_echo() and (event.is_action_pressed(&"advance") or event.is_action_pressed(&"interact") or event.is_action_pressed(&"restart")):
		advance_requested.emit()
		get_viewport().set_input_as_handled()
 
