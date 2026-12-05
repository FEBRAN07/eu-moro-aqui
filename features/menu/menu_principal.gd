
extends Control

func _on_iniciar_pressed():
	get_tree().change_scene_to_file("res://features/campaign/campaign.tscn")

func _on_creditos_pressed():
	get_tree().change_scene_to_file("res://features/menu/creditos.tscn")

func _on_sair_pressed():
	get_tree().quit()
