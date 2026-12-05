extends SceneTree
var _failed := false

func _initialize() -> void:
	call_deferred("_run")

func _check(condition: bool, message: String) -> void:
	if not condition:
		_failed = true
		push_error(message)

func _run() -> void:
	var phase: Node = load("res://features/phase_four/phase_four.tscn").instantiate()
	root.add_child(phase)
	await process_frame
	var vet: EMAInteractable = phase.clinic.get_node("Interactions/Veterinarian")
	var doctor: AnimatedSprite2D = vet.get_node("DocSprite")
	_check(doctor.visible and not vet.get_node("MotherSprite").visible, "Clinic must show the veterinarian sprite, including in scene previews.")
	var texture := doctor.sprite_frames.get_frame_texture(&"idle", 0)
	_check(texture.resource_path == "res://assets/team/npcs/veterinarian.png" and texture.get_size() == Vector2(296, 512), "Veterinarian must use the supplied human sprite instead of Tob.")
	_check(doctor.scale == Vector2(0.31, 0.31) and doctor.position == Vector2(10, -22) and doctor.texture_filter == CanvasItem.TEXTURE_FILTER_NEAREST, "Doctor must preserve proportions and align with the NPC's collision body.")
	var mother: EMAInteractable = phase.clinic.get_node("Interactions/Mother")
	_check(mother.get_node("MotherSprite").visible and not mother.get_node("DocSprite").visible, "Mother must retain her own appearance.")
	for line in phase.content.intro_cutscene.lines:
		phase.cutscene.advance()
	await phase.transition.finished
	phase.adult_accompanies = true
	phase._travel(phase.clinic)
	await phase.transition.finished
	_check(doctor.is_visible_in_tree() and doctor.animation == &"idle", "Entering the clinic must retain the veterinarian's selected artwork.")
	phase.player.global_position = vet.global_position
	phase.player.interaction_requested.emit()
	_check(phase.state == phase.State.COMPLETE and phase.affection == 2 and phase.ui.body.text == phase.content.vet_result, "Consultation must still complete professional care and award two hearts.")
	phase.ui.correct_sound.stop()
	phase.howl.stop()
	root.get_node("GameAudio").stop_all()
	await create_timer(0.15).timeout
	phase.queue_free()
	await process_frame
	if not _failed:
		print("PASS: veterinarian artwork, proportions/alignment, separate mother appearance, clinic transition and consultation reward.")
	quit(1 if _failed else 0)
