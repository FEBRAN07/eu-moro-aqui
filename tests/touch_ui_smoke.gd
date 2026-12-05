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

func _tap(point: Vector2) -> void:
	for pressed: bool in [true, false]:
		var touch := InputEventScreenTouch.new()
		touch.position = point
		touch.pressed = pressed
		root.push_input(touch)
		# Viewport.push_input tests do not generate the platform's emulated mouse.
		var mouse := InputEventMouseButton.new()
		mouse.device = InputEvent.DEVICE_ID_EMULATION
		mouse.position = point
		mouse.global_position = point
		mouse.button_index = MOUSE_BUTTON_LEFT
		mouse.pressed = pressed
		root.push_input(mouse)

func _run() -> void:
	root.size = Vector2i(1024, 512)
	var phase: Node = load("res://features/phase_one/phase_one.tscn").instantiate()
	phase.get_node("%PhaseUI").force_touch_controls = true
	root.add_child(phase)
	await _settle()
	_check(phase.ui.interact_button.visible, "Mobile HUD must expose an interaction button.")
	var initial: Vector2 = phase.player.position
	var first_line: String = phase.cutscene.dialogue.text
	_tap(phase.cutscene.next_button.get_global_rect().get_center())
	_check(phase.cutscene.dialogue.text != first_line, "Touch must advance cutscenes once.")
	_check(phase.player.position == initial and not phase.player.navigation.is_moving(), "Cutscene touches must not move the player.")
	for index in range(phase.content.intro_cutscene.lines.size() - 1):
		_tap(phase.cutscene.next_button.get_global_rect().get_center())
	await phase.transition.finished
	await _settle()
	_check(phase.state == phase.State.EXPLORE, "Touching through the intro must begin gameplay.")
	var frozen: Vector2 = phase.player.position
	_tap(Vector2(940, 100))
	await physics_frame
	_check(not phase.player.navigation.is_moving() and phase.player.position.is_equal_approx(frozen), "HUD taps must not become movement destinations.")
	# With the camera zoom/translation applied, this tap must retain its world goal.
	var goal: Vector2 = phase.player.global_position + Vector2(80, 40)
	var screen_goal: Vector2 = phase.player.get_canvas_transform() * goal
	_tap(screen_goal)
	await physics_frame
	await physics_frame
	_check(phase.player.navigation.is_moving() and phase.player.position.distance_to(frozen) > 0.1, "Touch movement must work through the phase camera transform.")
	phase.player.cancel_navigation()
	phase.player.global_position = phase.street.get_node("Interactions/Tob").global_position
	await physics_frame
	await physics_frame
	_check(not phase.ui.interact_button.disabled and not phase.player.prompt.text.begins_with("[E]"), "Nearby actions must enable the mobile button and remove keyboard-only prompts.")
	_tap(phase.ui.interact_button.get_global_rect().get_center())
	_check(phase.state == phase.State.FEEDBACK and phase.ui.heading.text == "Tob está com fome", "Touching Interagir must open the nearby action exactly once.")
	_check(not phase.player.navigation.is_moving() and phase.ui.interact_button.disabled, "Dialogue must stop movement and disable the interaction button.")
	_tap(phase.ui.next_button.get_global_rect().get_center())
	_check(phase.state == phase.State.EXPLORE, "Touch must dismiss feedback and restore exploration.")
	await physics_frame
	_check(not phase.player.navigation.is_moving(), "Dismissing feedback must not cause a destination tap behind it.")
	var selected: Array[StringName] = []
	phase.ui.choice_selected.connect(func(id: StringName) -> void: selected.append(id))
	phase.player.set_enabled(false)
	var options: Array[Dictionary] = [{"id": &"first", "text": "Primeira"}, {"id": &"second", "text": "Segunda"}]
	phase.ui.show_choices("Escolha", "Toque na opção.", options)
	await _settle()
	_tap(phase.ui.choice_buttons[1].get_global_rect().get_center())
	_check(selected == [&"second"], "Touch must select the button under the finger without duplicate activation.")
	for size: Vector2i in [Vector2i(1024, 512), Vector2i(1280, 800), Vector2i(1440, 720)]:
		root.size = size
		await _settle()
		var bounds := root.get_visible_rect()
		_check(bounds.encloses(phase.ui.interact_button.get_global_rect()) and phase.ui.interact_button.size.y >= 60, "Mobile interaction button must fit landscape phone/tablet layouts.")
		_check(bounds.encloses(phase.ui.get_node("Root/Sidebar").get_global_rect()), "Mobile HUD must remain inside the screen.")
	phase.ui.correct_sound.stop()
	phase.ui.incorrect_sound.stop()
	root.get_node("GameAudio").stop_all()
	await create_timer(0.15).timeout
	phase.queue_free()
	await process_frame
	if not _failed:
		print("PASS: touch cutscenes, HUD isolation, camera-space destinations, Interagir, dialogue/choice input isolation and phone/tablet layouts.")
	quit(1 if _failed else 0)
