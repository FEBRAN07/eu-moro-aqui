
extends Control

func _on_iniciar_button_pressed():
	get_tree().change_scene_to_file("res://features/campaign/campaign.tscn")

func _on_creditos_button_pressed():
	get_tree().change_scene_to_file("res://features/menu/creditos.tscn")

func _on_sair_button_pressed():
	get_tree().quit()
