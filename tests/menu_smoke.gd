extends SceneTree
var _failed := false

func _initialize() -> void:
	call_deferred("_run")

func _check(condition: bool, message: String) -> void:
	if not condition:
		_failed = true
		push_error(message)

func _settle() -> void:
	for index in range(4):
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
	_check(ProjectSettings.get_setting("application/run/main_scene") == "res://features/menu/MenuPrincipal.tscn", "Project must boot into the main menu.")
	change_scene_to_file("res://features/menu/MenuPrincipal.tscn")
	await _settle()
	var menu: Control = current_scene
	var screen := Rect2(0, 0, 1024, 512)
	_check(menu.get_node("Background").get_global_rect() == screen, "Menu artwork must fill the base viewport.")
	_check(menu.get_node("%Start").has_focus(), "Start must receive initial keyboard focus.")
	for name: String in ["Start", "Credits", "Quit"]:
		var button: TextureButton = menu.get_node("%" + name)
		_check(screen.encloses(button.get_global_rect()) and button.size == Vector2(262, 78), "Menu must preserve button artwork size within the viewport.")
		_check(button.get_global_rect().end.x < 700 and button.texture_normal.resource_path.begins_with("res://assets/team/menu/"), "Buttons must use team artwork and leave Tob visible on the right.")
	_key(KEY_DOWN)
	_check(menu.get_node("%Credits").has_focus(), "Arrow keys must navigate the menu.")
	_key(KEY_ENTER)
	await _settle()
	var credits: Control = current_scene
	_check(credits.name == &"Creditos", "Enter must open credits.")
	var team: GridContainer = credits.get_node("%Team")
	var expected := ["Responsável", "Função", "Felipe Brandes", "Programador", "Gabriel Martins", "Ilustrador/Programador", "Giovanna Rafaela L. T. Pereira", "Game Designer", "Gisele Brandelero Camargo", "Roteirista/Professora Coordenadora", "Manuella das Neves Bottega", "Artista de Assets 2D", "Vanderson Soares de Lima Junior", "Programador"]
	_check(team.columns == 2 and team.get_child_count() == expected.size(), "Credits must have two columns and all six contributors.")
	for index in expected.size():
		var label: Label = team.get_child(index)
		_check(label.text == expected[index], "Credits must preserve exact names and roles.")
		_check(screen.encloses(label.get_global_rect()), "Every credit must fit inside 1024x512.")
	_check(team.get_global_rect().end.y <= credits.get_node("%Back").get_global_rect().position.y, "Team table must not overlap the return button.")
	_check(credits.get_node("%Back").has_focus(), "Credits must focus the return button.")
	_key(KEY_ESCAPE)
	await _settle()
	_check(current_scene.name == &"MenuPrincipal", "Escape must return to the main menu.")
	_click(current_scene.get_node("%Credits"))
	await _settle()
	_check(current_scene.name == &"Creditos", "Mouse must open credits.")
	_click(current_scene.get_node("%Back"))
	await _settle()
	_check(current_scene.name == &"MenuPrincipal", "Return button must reopen the menu.")
	_click(current_scene.get_node("%Start"))
	await _settle()
	_check(current_scene.scene_file_path == "res://features/campaign/campaign.tscn" and current_scene.current_phase.cutscene.playing, "Start must launch a fresh campaign at its opening cutscene.")
	root.get_node("GameAudio").stop_all()
	await create_timer(0.15).timeout
	if not _failed:
		print("PASS: menu boot, team artwork, keyboard/mouse navigation, exact two-column credits, viewport layout, return and fresh campaign start.")
	quit(1 if _failed else 0)
