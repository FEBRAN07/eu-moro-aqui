extends SceneTree
var _failed := false

func _initialize() -> void:
	call_deferred("_run")

func _check(condition: bool, message: String) -> void:
	if not condition:
		_failed = true
		push_error(message)

func _settle() -> void:
	for frame in range(4):
		await process_frame

func _key(code: Key) -> void:
	for pressed: bool in [true, false]:
		var event := InputEventKey.new()
		event.keycode = code
		event.physical_keycode = code
		event.pressed = pressed
		root.push_input(event)

func _click(button: Control) -> void:
	var point := button.get_global_rect().get_center()
	var motion := InputEventMouseMotion.new()
	motion.position = point
	motion.global_position = point
	root.push_input(motion)
	for pressed: bool in [true, false]:
		var event := InputEventMouseButton.new()
		event.button_index = MOUSE_BUTTON_LEFT
		event.position = point
		event.global_position = point
		event.pressed = pressed
		root.push_input(event)

func _run() -> void:
	root.size = Vector2i(1024, 512)
	var selection: Node = root.get_node("CharacterSelection")
	_check(selection.count() == 18, "All eighteen supplied appearances must be available.")
	selection.choose(0)
	selection.step(-1)
	_check(selection.selected_index == 17, "Previous must wrap to the last appearance.")
	selection.step(1)
	_check(selection.selected_index == 0, "Next must wrap back to the first appearance.")
	var player: Node = (load("res://features/player/player.tscn") as PackedScene).instantiate()
	root.add_child(player)
	await process_frame
	var feet: CollisionShape2D = player.get_node("Feet")
	var original_shape := feet.shape
	var original_scale: Vector2 = player.anim.scale
	for index in selection.count():
		selection.choose(index)
		var frames: SpriteFrames = selection.get_frames()
		_check(frames.get_frame_count(&"idle") == 1 and frames.get_frame_count(&"walk") == 5, "Each appearance needs its matching idle image and five walking frames.")
		for animation: StringName in [&"idle", &"walk"]:
			for frame in frames.get_frame_count(animation):
				var texture := frames.get_frame_texture(animation, frame)
				_check(texture.resource_path.begins_with("res://assets/team/children/" + frames.resource_name + "/") and texture.get_size() == Vector2(320, 512), "Idle/walk frames must belong to the selected child and share a canvas.")
		_check(player.anim.sprite_frames == frames and feet.shape == original_shape and player.anim.scale == original_scale, "Appearance changes must affect visuals while preserving player geometry.")
		player.velocity = Vector2(100, 0)
		player._update_animation()
		_check(player.anim.animation == &"walk" and player.anim.flip_h, "Selected walking animation must preserve movement-facing behavior.")
		player.velocity = Vector2.ZERO
		player._update_animation()
		_check(player.anim.animation == &"idle", "Stopping must return to the selected idle appearance.")
	player.queue_free()
	await process_frame
	selection.choose(0)
	change_scene_to_file("res://features/menu/MenuPrincipal.tscn")
	await _settle()
	var menu: Control = current_scene
	var selector: PanelContainer = menu.get_node("%AppearanceSelector")
	var bounds := selector.get_global_rect()
	_check(Rect2(0, 0, 1024, 512).encloses(bounds) and bounds.position.x > 700 and bounds.end.y < 350, "Selector must fit on the right above Tob at the base resolution.")
	for name: String in ["Start", "Credits", "Quit"]:
		_check(not bounds.intersects(menu.get_node("%" + name).get_global_rect()), "Selector must not overlap title-screen buttons.")
	var previous: Button = selector.get_node("%PreviousAppearance")
	var next: Button = selector.get_node("%NextAppearance")
	_click(previous)
	_check(selection.selected_index == 17, "Mouse must cycle appearances directly on the title screen.")
	next.grab_focus()
	_key(KEY_RIGHT)
	_check(selection.selected_index == 0, "Arrow keys must cycle appearances when the selector is focused.")
	selection.choose(7)
	var chosen: SpriteFrames = selection.get_frames()
	_check(selector.get_node("%Portrait").texture == chosen.get_frame_texture(&"idle", 0) and selector.get_node("%AppearanceCounter").text == "8 / 18", "Portrait and counter must track the selected child.")
	menu.get_node("%Credits").pressed.emit()
	await _settle()
	current_scene.get_node("%Back").pressed.emit()
	await _settle()
	_check(selection.selected_index == 7 and current_scene.get_node("%AppearanceSelector/%Portrait").texture == chosen.get_frame_texture(&"idle", 0), "Returning from credits must preserve the selection and preview.")
	current_scene.get_node("%Start").pressed.emit()
	await _settle()
	var campaign: Node = current_scene
	for index in range(5):
		_check(campaign.current_phase.player.anim.sprite_frames == chosen, "Every phase must use the chosen appearance.")
		campaign.current_phase._restart()
		_check(campaign.current_phase.player.anim.sprite_frames == chosen, "Phase restart must preserve the selection.")
		campaign.current_phase.next_phase_requested.emit()
		if index == 4:
			await scene_changed
		else:
			await campaign.transition.finished
	await _settle()
	_check(current_scene.name == &"MenuPrincipal" and selection.get_frames() == chosen, "Campaign completion must return to the title with the chosen appearance.")
	current_scene.get_node("%Start").pressed.emit()
	await _settle()
	campaign = current_scene
	_check(campaign.phase_index == 0 and campaign.total_affection == 0 and campaign.current_phase.player.anim.sprite_frames == chosen, "Starting again from the title must reset progress while retaining appearance.")
	root.get_node("GameAudio").stop_all()
	await create_timer(0.15).timeout
	if not _failed:
		print("PASS: 18 matched appearances, wraparound, mouse/keyboard selector, title layout, idle/walk/facing, unchanged geometry, credits return and selection across five phases/restarts.")
	quit(1 if _failed else 0)
