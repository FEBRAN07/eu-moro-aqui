extends CanvasLayer
signal opening
@onready var host_ui: CanvasLayer = get_parent()
@onready var actions: Control = $Screen/Center
@onready var start_button: TextureButton = %Resume
@onready var credits: Control = %PauseCredits
var _opened := false
var _leaving := false
var _previous_focus: WeakRef

func _ready() -> void:
	start_button.pressed.connect(resume_game)
	%CreditsButton.pressed.connect(_show_credits)
	%ExitToTitle.pressed.connect(_exit_to_title)
	credits.back_requested.connect(_hide_credits)

func open_menu() -> void:
	if _opened or get_tree().paused or not host_ui.visible or not host_ui.can_process():
		return
	var focused := get_viewport().gui_get_focus_owner()
	_previous_focus = weakref(focused) if focused else null
	opening.emit()
	_release_movement()
	_opened = true
	_leaving = false
	credits.hide()
	actions.show()
	show()
	get_tree().paused = true
	start_button.grab_focus()

func resume_game() -> void:
	if not _opened or _leaving:
		return
	_opened = false
	credits.hide()
	hide()
	start_button.release_focus()
	get_tree().paused = false
	_release_movement()
	var focused := _previous_focus.get_ref() as Control if _previous_focus else null
	if is_instance_valid(focused) and focused.is_visible_in_tree():
		focused.grab_focus()
	_previous_focus = null

func _show_credits() -> void:
	actions.hide()
	credits.show()
	credits.get_node("%Back").grab_focus()

func _release_movement() -> void:
	for action: StringName in [&"move_left", &"move_right", &"move_up", &"move_down"]:
		Input.action_release(action)

func _hide_credits() -> void:
	credits.hide()
	actions.show()
	start_button.grab_focus()

func _exit_to_title() -> void:
	if _leaving:
		return
	_leaving = true
	get_tree().paused = false
	var error := get_tree().change_scene_to_file("res://features/menu/MenuPrincipal.tscn")
	if error != OK:
		_leaving = false
		get_tree().paused = true
		push_error("Não foi possível voltar à tela de título.")

func _input(event: InputEvent) -> void:
	if event.is_echo() or not event.is_action_pressed(&"ui_cancel"):
		return
	if _opened:
		get_viewport().set_input_as_handled()
		if credits.visible:
			_hide_credits()
		else:
			resume_game()
	elif host_ui.visible and host_ui.can_process():
		get_viewport().set_input_as_handled()
		open_menu()

func _exit_tree() -> void:
	if _opened:
		get_tree().paused = false
