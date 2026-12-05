extends SceneTree
var _failed := false
var audio: Node

func _initialize() -> void:
	call_deferred("_run")

func _check(condition: bool, message: String) -> void:
	if not condition:
		_failed = true
		push_error(message)

func _settle_audio() -> void:
	await create_timer(audio.fade_seconds + 0.15).timeout

func _run() -> void:
	audio = root.get_node("GameAudio")
	await _settle_audio()
	_check(audio.music.playing and not audio.rain.playing and not audio.birds.playing, "Boot must play ambient music only.")
	for player: AudioStreamPlayer in [audio.music, audio.rain, audio.birds]:
		_check(player.stream is AudioStreamMP3 and player.stream.loop and player.stream.get_length() > 0, "Every selected MP3 must load and loop.")
		_check(AudioServer.get_bus_index(player.bus) > 0, "Soundtrack players must use their dedicated buses.")
	var music_position: float = audio.music.get_playback_position()
	audio.set_phase(0)
	audio.set_phase(1)
	await process_frame
	_check(audio.music.get_playback_position() >= music_position, "Menu/phase changes must not restart uninterrupted music.")
	var second: Node = load("res://features/phase_two/phase_two.tscn").instantiate()
	root.add_child(second)
	_check(not audio.birds.playing, "Second-phase introduction must not play plaza birds.")
	for line in second.content.intro_cutscene.lines:
		second.cutscene.advance()
	await second.transition.finished
	second._travel(second.plaza)
	await second.transition.finished
	await _settle_audio()
	_check(audio.birds.playing and audio.music.playing and not audio.rain.playing, "Entering the plaza must layer birds over music.")
	# Exercise a real end-to-start wrap of the short bird recording.
	await create_timer(audio.birds.stream.get_length() + 0.2).timeout
	_check(audio.birds.playing, "Bird ambience must continue beyond the original recording length.")
	second._travel(second.street)
	await second.transition.finished
	await _settle_audio()
	_check(not audio.birds.playing and audio.music.playing, "Leaving the plaza must stop birds and preserve music.")
	second._travel(second.plaza)
	await second.transition.finished
	second._restart()
	await _settle_audio()
	_check(not audio.birds.playing, "Restarting phase two must clear plaza ambience.")
	second.queue_free()
	await process_frame
	var third: Node = load("res://features/phase_three/phase_three.tscn").instantiate()
	root.add_child(third)
	await _settle_audio()
	_check(third.cutscene.playing and audio.rain.playing and not audio.music.playing and not audio.birds.playing, "Third phase must replace music with rain from its opening cutscene.")
	audio.rain.play(audio.rain.stream.get_length() - 0.3)
	await create_timer(0.9).timeout
	_check(audio.rain.playing and audio.rain.get_playback_position() < 1.5 and audio.rain.get_stream_playback().get_loop_count() > 0, "Rain must wrap from the end to the beginning without stopping.")
	var rain_position: float = audio.rain.get_playback_position()
	third._restart()
	await process_frame
	_check(audio.rain.get_playback_position() >= rain_position, "Restarting the storm must not cut the rain recording.")
	third.queue_free()
	await process_frame
	var fourth: Node = load("res://features/phase_four/phase_four.tscn").instantiate()
	root.add_child(fourth)
	await _settle_audio()
	_check(audio.music.playing and not audio.rain.playing, "Fourth phase must restore music and stop rain.")
	fourth.queue_free()
	await process_frame
	audio.set_phase(3)
	await create_timer(0.1).timeout
	audio.set_phase(2)
	audio.set_plaza_active(true)
	await create_timer(0.1).timeout
	audio.set_phase(0)
	await _settle_audio()
	_check(audio.music.playing and not audio.rain.playing and not audio.birds.playing, "Rapid transitions must cancel stale fades and restore menu music only.")
	audio.stop_all()
	# Let the audio server release queued MP3 playbacks before headless teardown.
	await create_timer(0.15).timeout
	if not _failed:
		print("PASS: looping MP3s, dedicated buses, continuous music, plaza entry/exit/restart, bird loop, third-phase rain, fourth-phase restoration and interrupted fades.")
	quit(1 if _failed else 0)
