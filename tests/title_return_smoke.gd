extends SceneTree
var _failed := false

func _initialize() -> void:
	call_deferred("_run")

func _check(condition: bool, message: String) -> void:
	if not condition:
		_failed = true
		push_error(message)

func _settle() -> void:
	for frame in range(3):
		await process_frame

func _run() -> void:
	root.size = Vector2i(1024, 512)
	var selection: Node = root.get_node("CharacterSelection")
	selection.choose(5)
	var appearance: SpriteFrames = selection.get_frames()
	for adopted: bool in [true, false]:
		var game: Node = load("res://features/campaign/campaign.tscn").instantiate()
		game.phase_index = 4
		game.total_affection = 7
		game.doghouse_built = true
		root.add_child(game)
		current_scene = game
		await _settle()
		var final_phase: Node = game.current_phase
		for line in final_phase.content.intro_cutscene.lines:
			final_phase.cutscene.advance()
		await final_phase.transition.finished
		final_phase.adopted = adopted
		var points := 2 if adopted else 1
		var ending: EMACutsceneData = final_phase.content.adoption_ending if adopted else final_phase.content.temporary_ending
		final_phase._begin_ending(points, ending)
		await final_phase.transition.finished
		for line in ending.lines:
			final_phase.cutscene.advance()
		await final_phase.transition.finished
		_check(final_phase.state == final_phase.State.COMPLETE and game.total_affection == 7 + points, "Both endings must retain their narrative and final affection summary.")
		_check(final_phase.ui.next_button.text == "Voltar ao título", "Final summary must clearly offer return to title.")
		final_phase.ui.next_button.pressed.emit()
		final_phase.ui.advance_requested.emit()
		await scene_changed
		await _settle()
		_check(current_scene.name == &"MenuPrincipal" and not is_instance_valid(game), "Completing the campaign must unload it and return to the title, even with duplicate input.")
		_check(selection.get_frames() == appearance and current_scene.get_node("%AppearanceSelector/%Portrait").texture == appearance.get_frame_texture(&"idle", 0), "Title must preserve the selected appearance.")
		current_scene.get_node("%Start").pressed.emit()
		await scene_changed
		await _settle()
		var fresh: Node = current_scene
		_check(fresh.phase_index == 0 and fresh.total_affection == 0 and not fresh.doghouse_built and fresh.current_phase.cutscene.playing, "Start must begin a new game with cleared affection and doghouse state.")
		_check(fresh.current_phase.player.anim.sprite_frames == appearance, "New game must use the appearance selected on the title.")
		fresh.queue_free()
		current_scene = null
		await _settle()
	root.get_node("GameAudio").stop_all()
	await create_timer(0.15).timeout
	if not _failed:
		print("PASS: adoption/temporary endings, final score, return-to-title button, duplicate input guard, old campaign disposal, appearance persistence and clean new-game state.")
	quit(1 if _failed else 0)
