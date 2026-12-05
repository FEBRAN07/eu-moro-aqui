extends SceneTree
var _failed := false

func _initialize() -> void:
	call_deferred("_run")

func _check(condition: bool, message: String) -> void:
	if not condition:
		_failed = true
		push_error(message)

func _touch(point: Vector2, pressed: bool, finger := 0) -> void:
	var event := InputEventScreenTouch.new()
	event.position = point
	event.pressed = pressed
	event.index = finger
	root.push_input(event)

func _run() -> void:
	root.size = Vector2i(1024, 512)
	var world := Node2D.new()
	root.add_child(world)
	var obstacle := StaticBody2D.new()
	var collision := CollisionShape2D.new()
	var shape := RectangleShape2D.new()
	shape.size = Vector2(160, 150)
	collision.shape = shape
	obstacle.position = Vector2(440, 295)
	obstacle.add_child(collision)
	world.add_child(obstacle)
	var player: Node = load("res://features/player/player.tscn").instantiate()
	world.add_child(player)
	player.walk_bounds = Rect2(20, 40, 760, 420)
	player.position = Vector2(150, 300)
	await physics_frame
	await physics_frame
	var interactions: Array[int] = [0]
	player.interaction_requested.connect(func() -> void: interactions[0] += 1)
	var goal := Vector2(750, 300)
	_touch(goal, true)
	_touch(goal, false)
	for frame in range(240):
		await physics_frame
		_check(not Rect2(360, 220, 160, 150).has_point(player.global_position + Vector2(-5, 23.5)), "Touch movement must never cross the obstacle.")
		if player.global_position.distance_to(goal) < 3.0:
			break
	_check(player.global_position.distance_to(goal) < 3.0, "Tap-to-move must navigate around a blocking wall and reach the destination (position=%s)." % player.global_position)
	_check(interactions[0] == 0, "A movement tap must not count as an interaction.")
	var emulated := InputEventMouseButton.new()
	emulated.device = InputEvent.DEVICE_ID_EMULATION
	emulated.button_index = MOUSE_BUTTON_LEFT
	emulated.pressed = true
	root.push_input(emulated)
	_check(interactions[0] == 0, "Emulated Android mouse events must not trigger gameplay interactions.")
	player.controls._unhandled_input(emulated)
	_check(interactions[0] == 0, "Input adapter must ignore synthetic mouse interaction events.")
	_touch(Vector2(650, 420), true)
	_touch(Vector2(650, 420), false)
	await physics_frame
	player.set_enabled(false)
	var frozen: Vector2 = player.position
	for frame in range(4):
		await physics_frame
	_check(player.position.is_equal_approx(frozen) and not player.navigation.is_moving(), "Opening a dialogue must cancel touch movement immediately.")
	_touch(Vector2(200, 400), true)
	player.set_enabled(true)
	await physics_frame
	_check(not player.navigation.is_moving(), "Touching during a dialogue must not queue movement for afterward.")
	_touch(Vector2(200, 400), false)
	_touch(Vector2(200, 400), true)
	_touch(Vector2(200, 400), false)
	await physics_frame
	Input.action_press(&"move_right")
	await physics_frame
	await physics_frame
	_check(not player.navigation.is_moving() and player.velocity.x > 0, "Desktop movement must override the touch route.")
	Input.action_release(&"move_right")
	player.cancel_navigation()
	player.navigation.set_destination(Vector2(400, 280), player.walk_bounds)
	for frame in range(180):
		await physics_frame
		if not player.navigation.is_moving():
			break
	_check(not Rect2(360, 220, 160, 150).has_point(player.global_position + Vector2(-5, 23.5)), "Tapping inside an obstacle must select a reachable point outside it.")
	player.cancel_navigation()
	_touch(Vector2(200, 400), true)
	await physics_frame
	var cancel := InputEventScreenTouch.new()
	cancel.index = 0
	cancel.canceled = true
	root.push_input(cancel)
	_check(not player.navigation.is_moving(), "Cancelled screen touches must clear movement.")
	world.queue_free()
	await process_frame
	await _check_phase_targets()
	root.get_node("GameAudio").stop_all()
	await create_timer(0.15).timeout
	if not _failed:
		print("PASS: touch paths around collisions, blocked destinations, no accidental interaction, modal cancellation, no queued touches and keyboard override.")
	quit(1 if _failed else 0)

func _check_phase_targets() -> void:
	for number: String in ["one", "two", "three", "four", "five"]:
		var phase: Node = load("res://features/phase_%s/phase_%s.tscn" % [number, number]).instantiate()
		root.add_child(phase)
		await process_frame
		for line in phase.content.intro_cutscene.lines:
			phase.cutscene.advance()
		await phase.transition.finished
		var areas: Array[Node] = [phase.street, phase.house]
		if number == "two":
			areas.append(phase.plaza)
		if number == "four":
			areas.append(phase.clinic)
		for area in areas:
			for other in areas:
				other.set_active(other == area)
			phase.player.walk_bounds = area.walk_bounds
			phase.player.global_position = area.spawn.global_position
			phase.player.set_enabled(false)
			await physics_frame
			await physics_frame
			for target in area.interactions.get_children():
				if not target.visible or not target.available:
					continue
				phase.player.navigation.set_destination(target.global_position, area.walk_bounds)
				var path: PackedVector2Array = phase.player.navigation._path
				var distance: float = path[-1].distance_to(target.global_position) if not path.is_empty() else INF
				_check(distance < target.radius, "Touch route must approach %s/%s/%s within interaction range." % [number, area.name, target.name])
				var previous: Vector2 = phase.player.global_position
				for point in path:
					_check(phase.player.navigation._can_travel(previous, point), "Every smoothed route segment must clear the player's collision shape.")
					previous = point
				phase.player.navigation.clear()
		phase.ui.correct_sound.stop()
		phase.ui.incorrect_sound.stop()
		if number == "four":
			phase.howl.stop()
		phase.queue_free()
		await process_frame
