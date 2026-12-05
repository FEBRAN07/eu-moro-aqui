extends SceneTree
var _failed := false

func _initialize() -> void:
	call_deferred("_run")

func _check(condition: bool, message: String) -> void:
	if not condition:
		_failed = true
		push_error(message)

func _run() -> void:
	var frames := load("res://features/tob/tob_idle.tres") as SpriteFrames
	_check(frames.get_frame_count(&"walk") == 7 and frames.get_animation_loop(&"walk"), "Walking must contain seven looping frames.")
	for index in range(7):
		var texture := frames.get_frame_texture(&"walk", index) as AtlasTexture
		_check(texture.atlas.resource_path == "res://assets/team/tob_walk/Frame%d.png" % (index + 10), "Walking frames must preserve numeric source order.")
		_check(texture.get_size() == frames.get_frame_texture(&"idle", 0).get_size(), "Idle and walking must share an aligned logical canvas.")
	# The transparent crop preserves the original idle's visible position.
	var original_scale := Vector2(0.29919437, 0.34277347)
	var old_idle_position := Vector2(61, -24.000015) + (Vector2(112, 170) - Vector2(512, 256)) * original_scale
	for number: String in ["two", "three"]:
		var phase: Node = load("res://features/phase_%s/phase_%s.tscn" % [number, number]).instantiate()
		root.add_child(phase)
		await process_frame
		var follow: EMAFollowComponent = phase.follow
		var actor := follow.actor
		var visual := actor.get_node("%Visual") as AnimatedSprite2D
		visual.process_mode = Node.PROCESS_MODE_ALWAYS
		_check((visual.position + (Vector2(112, 170) - Vector2(288, 256)) * visual.scale).is_equal_approx(old_idle_position), "Transparent alignment must preserve Tob's idle placement.")
		var initial := actor.global_position
		follow.target.global_position = initial + Vector2(300, 0)
		follow.following = true
		follow._physics_process(0.1)
		_check(actor.global_position.x > initial.x and visual.animation == &"walk" and not visual.flip_h, "Moving right must retain the original right-facing walking artwork.")
		var first_frame := visual.frame
		await create_timer(0.2).timeout
		_check(visual.frame != first_frame, "Walking animation must advance rather than restart each tick.")
		follow.target.global_position = actor.global_position + Vector2(-300, 0)
		follow._physics_process(0.1)
		_check(visual.animation == &"walk" and visual.flip_h, "Moving left must mirror the right-facing walking artwork.")
		follow.target.global_position = actor.global_position + Vector2(10, 0)
		follow._physics_process(0.1)
		_check(visual.animation == &"idle" and visual.flip_h, "Stopping near the target must return to idle facing the last movement direction.")
		follow.target.global_position = actor.global_position + Vector2(300, 0)
		follow._physics_process(0.1)
		follow.following = false
		_check(visual.animation == &"idle", "Pausing following must immediately end walking.")
		for pose: StringName in [&"sad", &"sick"]:
			visual.play(pose)
			follow._physics_process(0.1)
			_check(visual.animation == pose, "Inactive following must preserve authored sad/sick poses.")
		phase.queue_free()
		await process_frame
	root.get_node("GameAudio").stop_all()
	await create_timer(0.15).timeout
	if not _failed:
		print("PASS: seven ordered/aligned walk frames, original idle placement, moving/idle transitions, playback, left/right facing, paused following and preserved sad/sick poses in phases two/three.")
	quit(1 if _failed else 0)
