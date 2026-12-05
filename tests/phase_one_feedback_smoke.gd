extends SceneTree
var _failed := false

func _initialize() -> void:
	call_deferred("_run")

func _check(condition: bool, message: String) -> void:
	if not condition:
		_failed = true
		push_error(message)

func _run() -> void:
	var phase: Node = load("res://features/phase_one/phase_one.tscn").instantiate()
	root.add_child(phase)
	await process_frame
	for line in phase.content.intro_cutscene.lines:
		phase.cutscene.advance()
	await phase.transition.finished
	phase.player.global_position = phase.street.get_node("Interactions/Tob").global_position
	phase.player.interaction_requested.emit()
	_check(phase.state == phase.State.FEEDBACK and phase.ui.body.text.contains("procure ração"), "Initial Tob interaction must still explain the objective.")
	_check(phase.ui.modal.theme_type_variation == &"" and not phase.ui.incorrect_sound.playing, "Initial interaction is neutral guidance, without the incorrect-choice sound.")
	phase.ui.advance_requested.emit()
	phase._set_area(phase.house)
	phase.player.global_position = phase.house.get_node("Interactions/Water").global_position
	phase.player.interaction_requested.emit()
	_check(phase.has_water and not phase.has_food, "Water collection must preserve the missing-food prerequisite.")
	phase.ui.advance_requested.emit()
	phase._set_area(phase.street)
	phase.player.global_position = phase.street.get_node("Interactions/Tob").global_position
	phase.player.interaction_requested.emit()
	_check(phase.affection == 0 and phase.state == phase.State.FEEDBACK, "Talking without food must not complete the phase.")
	_check(phase.ui.modal.theme_type_variation == &"" and not phase.ui.incorrect_sound.playing, "Repeated guidance with water only must also remain neutral and silent.")
	phase.ui.advance_requested.emit()
	phase._set_area(phase.house)
	phase.player.global_position = phase.house.get_node("Interactions/Leftovers").global_position
	phase.player.interaction_requested.emit()
	_check(phase.ui.modal.theme_type_variation == &"ErrorMessage" and phase.ui.incorrect_sound.playing, "Choosing leftovers must retain the incorrect-choice sound and red feedback.")
	phase.ui.incorrect_sound.stop()
	root.get_node("GameAudio").stop_all()
	await create_timer(0.15).timeout
	phase.queue_free()
	await process_frame
	if not _failed:
		print("PASS: initial/repeated Tob interactions give silent neutral guidance; food prerequisite and incorrect-leftovers audio remain intact.")
	quit(1 if _failed else 0)
