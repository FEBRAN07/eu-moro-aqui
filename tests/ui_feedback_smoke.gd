extends SceneTree
var _failed := false
var _selected: StringName = &""
var _selection_count := 0

func _initialize() -> void:
	call_deferred("_run")

func _check(condition: bool, message: String) -> void:
	if not condition:
		_failed = true
		push_error(message)

func _run() -> void:
	# Headless windows default to 64x64; GUI hit tests need the intended viewport.
	root.size = Vector2i(1024, 512)
	var ui := (load("res://features/ui/phase_ui.tscn") as PackedScene).instantiate() as EMAPhaseUI
	root.add_child(ui)
	await process_frame
	var sidebar: PanelContainer = ui.get_node("Root/Sidebar")
	var sidebar_style := sidebar.get_theme_stylebox("panel")
	var neutral := ui.modal.get_theme_stylebox("panel") as StyleBoxFlat
	var neutral_color := neutral.bg_color
	var sound_completions: Array[int] = [0]
	ui.incorrect_sound.finished.connect(func() -> void: sound_completions[0] += 1)
	ui.show_message("Correto", "Ração e água fresca.", "Continuar", EMAPhaseUI.Feedback.SUCCESS)
	_check(not ui.incorrect_sound.playing, "Correct choices must not play the incorrect-choice jingle.")
	_check(ui.correct_sound.playing and ui.correct_sound.stream.resource_path == "res://assets/audio/correct_choice.mp3" and not ui.correct_sound.stream.loop, "Correct feedback must play the supplied success jingle once.")
	_check(ui.correct_sound.bus == &"SFX" and AudioServer.get_bus_index(&"SFX") > 0, "Correct-choice sound must use the effects bus.")
	var green := ui.modal.get_theme_stylebox("panel") as StyleBoxFlat
	_check(green.bg_color.g > green.bg_color.r and green.bg_color.g > green.bg_color.b, "Success panel must resolve to a green style.")
	ui.show_message("Incorreto", "Restos temperados.", "Continuar", EMAPhaseUI.Feedback.ERROR)
	var red := ui.modal.get_theme_stylebox("panel") as StyleBoxFlat
	_check(ui.incorrect_sound.playing and ui.incorrect_sound.stream.resource_path == "res://assets/audio/incorrect_choice.mp3" and not ui.incorrect_sound.stream.loop, "Incorrect feedback must play the supplied MP3 without looping.")
	_check(AudioServer.get_bus_index(ui.incorrect_sound.bus) >= 0, "The configured incorrect-choice bus must exist.")
	_check(not ui.correct_sound.playing, "Error feedback must stop an overlapping success jingle.")
	var deadline := Time.get_ticks_msec() + int((ui.incorrect_sound.stream.get_length() + 1.0) * 1000)
	while ui.incorrect_sound.playing and Time.get_ticks_msec() < deadline:
		await create_timer(0.05).timeout
	_check(not ui.incorrect_sound.playing and sound_completions[0] == 1, "One incorrect choice must finish its jingle once without repeating.")
	_check(red.bg_color.r > red.bg_color.g and red.bg_color.r > red.bg_color.b, "Error panel must resolve to a red style.")
	_check(sidebar.get_theme_stylebox("panel") == sidebar_style and neutral.bg_color == neutral_color, "Feedback must not mutate the shared theme or sidebar.")
	ui.show_message("Informação", "Mensagem neutra.")
	_check(not ui.incorrect_sound.playing, "Neutral feedback must not trigger the incorrect-choice sound.")
	_check(not ui.correct_sound.playing, "Neutral feedback must not trigger the correct-choice sound.")
	_check(ui.modal.get_theme_stylebox("panel") == neutral, "Default message must reset the feedback color.")
	var default_heading_color := ui.heading.get_theme_color("font_color")
	ui.show_dialogue_choices("Criança", "Vamos ajudar Tob?", [{"id": &"help", "text": "Ajudar"}])
	_check((ui.modal.get_theme_stylebox("panel") as StyleBoxFlat).bg_color.is_equal_approx(Color(Color("#004D00"), 0.75)) and ui.choices.visible, "Child dialogue choices must use #004D00.")
	ui.show_dialogue("Mãe", "Vamos juntos à clínica.")
	_check((ui.modal.get_theme_stylebox("panel") as StyleBoxFlat).bg_color.is_equal_approx(Color(Color("#4D1966"), 0.75)), "Mother dialogue must use #4D1966.")
	_check(ui.heading.text == "Mãe" and ui.body.text == "Vamos juntos à clínica." and not ui.choices.visible, "Mother must speak in her own box without retaining the child's text or choices.")
	_check(ui.heading.get_theme_color("font_color") == Color.WHITE, "Colored dialogue headings must remain readable.")
	ui.show_message("Informação", "Mensagem neutra.")
	_check(ui.modal.get_theme_stylebox("panel") == neutral and ui.heading.get_theme_color("font_color") == default_heading_color, "Neutral messages must restore panel and heading after dialogue.")
	ui.show_message("Correto", "Outra mensagem.", "Continuar", EMAPhaseUI.Feedback.SUCCESS)
	var success_completions: Array[int] = [0]
	ui.correct_sound.finished.connect(func() -> void: success_completions[0] += 1)
	deadline = Time.get_ticks_msec() + int((ui.correct_sound.stream.get_length() + 1.0) * 1000)
	while ui.correct_sound.playing and Time.get_ticks_msec() < deadline:
		await create_timer(0.05).timeout
	_check(not ui.correct_sound.playing and not ui.incorrect_sound.playing and success_completions[0] == 1, "Success jingle must finish once, without looping or triggering the error sound.")
	ui.hide_message()
	_check(not ui.modal.visible and ui.modal.theme_type_variation == &"", "Hiding a message must reset its style.")
	ui.choice_selected.connect(func(id: StringName) -> void:
		_selected = id
		_selection_count += 1)
	ui.show_choices("Escolha", "Uma ação por vez.", [{"id": &"play", "text": "Brincar"}, {"id": &"cancel", "text": "Voltar"}])
	await process_frame
	await process_frame
	_check(not ui.next_button.visible and ui.choice_buttons[0].has_focus(), "Choice menu must focus its first option and hide generic advance.")
	for pressed: bool in [true, false]:
		var key := InputEventKey.new()
		key.physical_keycode = KEY_ENTER
		key.keycode = KEY_ENTER
		key.pressed = pressed
		root.push_input(key)
	_check(_selected == &"play" and _selection_count == 1 and not ui.modal.visible, "Keyboard must select exactly one choice and close the menu.")
	ui.show_choices("Escolha", "Outra ação.", [{"id": &"play", "text": "Brincar"}, {"id": &"cancel", "text": "Voltar"}])
	await process_frame
	await process_frame
	var point := ui.choice_buttons[1].get_global_rect().get_center()
	var motion := InputEventMouseMotion.new()
	motion.position = point
	motion.global_position = point
	root.push_input(motion)
	await process_frame
	for pressed: bool in [true, false]:
		var click := InputEventMouseButton.new()
		click.button_index = MOUSE_BUTTON_LEFT
		click.position = point
		click.global_position = point
		click.pressed = pressed
		root.push_input(click)
	_check(_selected == &"cancel" and _selection_count == 2, "Mouse must select the requested option without double activation (selected=%s, count=%d, point=%s)." % [_selected, _selection_count, point])
	ui.queue_free()
	await process_frame
	root.get_node("GameAudio").stop_all()
	await create_timer(0.15).timeout
	if not _failed:
		print("PASS: green/red feedback styles, neutral reset, shared theme isolation and keyboard/mouse choices.")
	quit(1 if _failed else 0)
