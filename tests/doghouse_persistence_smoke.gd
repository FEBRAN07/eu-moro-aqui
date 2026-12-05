extends SceneTree
var _failed := false
 
func _initialize() -> void:
	call_deferred("_run")
 
func _check(condition: bool, message: String) -> void:
	if not condition:
		_failed = true
		push_error(message)
 
func _intro(phase: Node) -> void:
	for line in phase.content.intro_cutscene.lines: phase.cutscene.advance()
	await phase.transition.finished
 
func _interact(phase: Node, point: Vector2) -> void:
	phase.player.position = point
	phase.player.interaction_requested.emit()
 
func _doghouse(phase: Node) -> Node2D:
	return phase.street.get_node("Scenery/Doghouse")
 
func _collider_disabled(phase: Node) -> bool:
	return (_doghouse(phase).get_node("StaticBody2D/CollisionShape2D") as CollisionShape2D).disabled
 
func _run() -> void:
	# Use the real campaign owner with its last three phases to exercise both
	# propagation boundaries and the full restart without repeating phase-one setup.
	var game: Node = load("res://features/campaign/campaign.tscn").instantiate()
	var stages: Array[PackedScene] = [load("res://features/phase_three/phase_three.tscn"), load("res://features/phase_four/phase_four.tscn"), load("res://features/phase_five/phase_five.tscn")]
	game.phases = stages
	root.add_child(game)
	current_scene = game
	var third: Node = game.current_phase
	_check(not game.doghouse_built and not _doghouse(third).visible, "New campaign must start without a constructed doghouse.")
	await _intro(third)
	_interact(third, Vector2(317, 385))
	await third.transition.finished
	_interact(third, third.house.get_node("Interactions/Kennel").position)
	_check(not game.doghouse_built, "Collecting the doghouse must not count as assembling it.")
	third.ui.advance_requested.emit()
	_interact(third, third.house.get_node("Interactions/Door").position)
	await third.transition.finished
	_interact(third, third.tob.position)
	third.ui.choice_buttons[1].pressed.emit()
	_check(game.doghouse_built and third.affection == 1 and _doghouse(third).is_visible_in_tree(), "Actual assembly must record the world change and preserve its one-heart reward.")
	_check(_doghouse(third).position.x + 56 < third.street.get_node("Scenery/Pole").position.x, "The entire doghouse must sit to the left of the pole.")
	var walls: Color = _doghouse(third).get_node("Walls").color
	var roof: Color = _doghouse(third).get_node("Roof").color
	_check(walls.r > walls.g * 2 and roof.r > roof.g * 2, "Doghouse walls and roof must use red tones.")
	await process_frame
	_check(_collider_disabled(third), "Doghouse must not collide in phase three, even after being assembled.")
	third.ui.advance_requested.emit()
	await game.transition.finished
	var fourth: Node = game.current_phase
	_check(game.doghouse_built and _doghouse(fourth).visible, "Phase four must inherit the assembled doghouse.")
	_check(fourth.cutscene.background.texture.resource_path.ends_with("/poste_casinha.png"), "Phase-four cutscene must reflect the assembled doghouse.")
	_check(fourth.content.intro_cutscene.background.resource_path.ends_with("/poste.png"), "Conditional artwork must not mutate the shared intro Resource.")
	await _intro(fourth)
	_check(_doghouse(fourth).is_visible_in_tree(), "Doghouse must appear when phase-four gameplay starts.")
	await process_frame
	_check(not _collider_disabled(fourth), "Doghouse must collide in phase four when it was chosen in phase three.")
	_interact(fourth, Vector2(317, 385))
	await fourth.transition.finished
	_interact(fourth, Vector2(570, 400))
	fourth.ui.choice_buttons[0].pressed.emit()
	fourth.ui.advance_requested.emit()
	_interact(fourth, fourth.house.get_node("Interactions/Door").position)
	await fourth.transition.finished
	_check(_doghouse(fourth).is_visible_in_tree(), "House/street transitions must retain the doghouse.")
	_interact(fourth, fourth.street.get_node("Interactions/Tob").position)
	fourth.ui.choice_buttons[1].pressed.emit()
	_check(fourth.affection == 1, "Adult-guided care must still finish phase four normally.")
	fourth.ui.advance_requested.emit()
	await game.transition.finished
	var fifth: Node = game.current_phase
	_check(fifth.cutscene.background.texture.resource_path.ends_with("/poste_casinha.png"), "Final introduction must also preserve the doghouse in its artwork.")
	await _intro(fifth)
	_check(game.doghouse_built and _doghouse(fifth).is_visible_in_tree(), "Final phase must also retain the red doghouse.")
	await process_frame
	_check(not _collider_disabled(fifth), "Doghouse must collide in phase five when it was chosen in phase three.")
	_interact(fifth, fifth.tob.position)
	fifth.ui.choice_buttons[2].pressed.emit()
	fifth.ui.advance_requested.emit()
	_interact(fifth, Vector2(317, 385))
	await fifth.transition.finished
	_interact(fifth, Vector2(570, 400))
	fifth.ui.choice_buttons[0].pressed.emit()
	await fifth.transition.finished
	for line in fifth.content.adoption_ending.lines: fifth.cutscene.advance()
	await fifth.transition.finished
	fifth.ui.advance_requested.emit()
	await scene_changed
	_check(current_scene.name == &"MenuPrincipal", "Campaign ending must return to the title.")
	current_scene.get_node("%Start").pressed.emit()
	await scene_changed
	game = current_scene
	_check(game.phase_index == 0 and not game.doghouse_built and not _doghouse(game.current_phase).visible, "Full campaign restart must clear the constructed doghouse.")
	_check(game.current_phase.cutscene.background_replacements.is_empty(), "Restart must discard conditional artwork along with world state.")
	game.queue_free()
	await process_frame
	if not _failed:
		print("PASS: assembly-only persistence, red palette, phases 3→4→5, area transitions, normal rewards and full restart cleanup.")
	quit(1 if _failed else 0)
 
