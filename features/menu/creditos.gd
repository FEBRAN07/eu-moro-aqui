
extends Control

signal back_requested
@export var embedded_mode := false
var _returning := false

func _ready() -> void:
	if embedded_mode:
		$Background.hide()
		%Back.text = "Voltar"
	else:
		GameAudio.set_phase(0)
		%Back.grab_focus()

func _on_voltar_pressed() -> void:
	if embedded_mode:
		back_requested.emit()
		return
	if _returning:
		return
	_returning = true
	var error := get_tree().change_scene_to_file("res://features/menu/MenuPrincipal.tscn")
	if error != OK:
		_returning = false
		push_error("Não foi possível voltar ao menu.")

func _unhandled_input(event: InputEvent) -> void:
	if is_visible_in_tree() and event.is_action_pressed(&"ui_cancel") and not event.is_echo():
		get_viewport().set_input_as_handled()
		_on_voltar_pressed()
