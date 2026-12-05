
extends Control

var _opening := false

func _ready() -> void:
	GameAudio.set_phase(0)
	%Start.grab_focus()

func _open_scene(path: String) -> void:
	if _opening:
		return
	_opening = true
	var error := get_tree().change_scene_to_file(path)
	if error != OK:
		_opening = false
		push_error("Não foi possível abrir a tela: %s" % path)

func _on_iniciar_pressed() -> void:
	_open_scene("res://features/campaign/campaign.tscn")

func _on_creditos_pressed() -> void:
	_open_scene("res://features/menu/creditos.tscn")

func _on_sair_pressed() -> void:
	get_tree().quit()
