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

func _tap(control: Control) -> void:
	var point := control.get_global_rect().get_center()
	for pressed: bool in [true, false]:
		var touch := InputEventScreenTouch.new()
		touch.position = point
		touch.pressed = pressed
		root.push_input(touch, true)
		var mouse := InputEventMouseButton.new()
		mouse.device = InputEvent.DEVICE_ID_EMULATION
		mouse.position = point
		mouse.global_position = point
		mouse.button_index = MOUSE_BUTTON_LEFT
		mouse.pressed = pressed
		root.push_input(mouse, true)

func _escape() -> void:
	for pressed: bool in [true, false]:
		var key := InputEventKey.new()
		key.keycode = KEY_ESCAPE
		key.physical_keycode = KEY_ESCAPE
		key.pressed = pressed
		root.push_input(key)

func _run() -> void:
	root.size = Vector2i(1024, 512)
	var game: Node = load("res://features/campaign/campaign.tscn").instantiate()
	game.phase_index = 2
	game.total_affection = 4
	root.add_child(game)
	current_scene = game
	var phase: Node = game.current_phase
	phase.ui.enable_touch_controls()
	await _settle()
	var menu: Node = phase.ui.pause_menu
	menu.open_menu()
	_check(not paused and not menu.visible, "Gameplay pause must not open over the introduction.")
	for line in phase.content.intro_cutscene.lines:
		phase.cutscene.advance()
	await phase.transition.finished
	phase.has_cloth = true
	phase.player._request_touch_move(phase.player.get_canvas_transform() * (phase.player.global_position + Vector2(80, 40)))
	await physics_frame
	await physics_frame
	_tap(phase.ui.pause_button)
	await _settle()
	var position: Vector2 = phase.player.global_position
	_check(paused and menu.visible and not phase.player.navigation.is_moving(), "Menu button must pause the current game and clear pending movement.")
	_check(menu.get_node("Screen/Dim").color == Color(0, 0, 0, 0.5), "Pause must darken the actual gameplay with a 50% black overlay.")
	_check(menu.get_node("%Resume").texture_normal.resource_path.ends_with("/start.png") and menu.get_node("%CreditsButton").texture_normal.resource_path.ends_with("/credito.png") and menu.get_node("%ExitToTitle").texture_normal.resource_path.ends_with("/sair.png"), "Pause buttons must reuse title-screen artwork.")
	await create_timer(0.2).timeout
	_check(phase.player.global_position == position and phase.has_cloth and game.total_affection == 4, "Pause must freeze movement and retain progress.")
	_tap(menu.get_node("%CreditsButton"))
	await _settle()
	var credits: Control = menu.get_node("%PauseCredits")
	_check(paused and current_scene == game and credits.visible and not credits.get_node("Background").visible, "Credits must overlay the paused gameplay without replacing the campaign or background.")
	_check(root.get_node("GameAudio")._phase == 3 and root.get_node("GameAudio").rain.playing, "Pause credits must retain the phase's rain soundtrack.")
	_check(credits.get_node("%Team").get_child_count() == 14, "Embedded credits must retain both headers and all six contributors.")
	_tap(credits.get_node("%Back"))
	_check(paused and not credits.visible and menu.get_node("Screen/Center").visible, "Credits return must show the pause menu while staying paused.")
	_tap(menu.get_node("%Resume"))
	await physics_frame
	await physics_frame
	_check(not paused and not menu.visible and phase.player.global_position == position and phase.has_cloth, "Start must resume the same phase and position, preserving inventory.")
	phase._feedback("Orientação", "Mensagem em andamento.")
	phase.ui.next_button.grab_focus()
	_escape()
	_check(paused, "Escape must open the pause menu.")
	_tap(menu.get_node("%CreditsButton"))
	_escape()
	_check(paused and not credits.visible, "Escape in credits must return to pause, not exit the campaign.")
	_escape()
	_check(not paused and phase.ui.modal.visible and phase.ui.next_button.has_focus(), "Resume must preserve an open dialogue and restore keyboard focus.")
	phase.ui.advance_requested.emit()
	_escape()
	for size: Vector2i in [Vector2i(1024, 512), Vector2i(1280, 800), Vector2i(1440, 720)]:
		root.size = size
		await _settle()
		var bounds := root.get_visible_rect()
		_check(bounds.encloses(menu.get_node("%Resume").get_global_rect()) and bounds.encloses(menu.get_node("%ExitToTitle").get_global_rect()), "Pause controls must fit phone/tablet landscape layouts.")
		_check(bounds.encloses(phase.ui.pause_button.get_global_rect()) and bounds.encloses(phase.ui.interact_button.get_global_rect()), "Mobile gameplay controls must still fit with the Menu button.")
	_tap(menu.get_node("%ExitToTitle"))
	await scene_changed
	await _settle()
	_check(not paused and current_scene.name == &"MenuPrincipal" and not is_instance_valid(game), "Sair must discard the campaign and open an unpaused title screen.")
	current_scene.get_node("%Start").pressed.emit()
	await scene_changed
	await _settle()
	_check(current_scene.phase_index == 0 and current_scene.total_affection == 0 and not paused, "A new game after leaving pause must start cleanly.")
	root.get_node("GameAudio").stop_all()
	await create_timer(0.15).timeout
	if not _failed:
		print("PASS: gameplay Menu button, 50% dim overlay, frozen state, shared button art, embedded credits, rain preservation, resume/focus, touch/Escape, mobile layout and exit to an unpaused title.")
	quit(1 if _failed else 0)
