extends SceneTree
## The shared pavement must keep actors on the sidewalk and the house above it.
var _failed := false

func _initialize() -> void:
	call_deferred("_run")

func _check(condition: bool, message: String) -> void:
	if not condition:
		_failed = true
		push_error(message)

func _run() -> void:
	for path: String in ["res://features/environments/street.tscn", "res://features/phase_two/street.tscn", "res://features/phase_three/street.tscn", "res://features/phase_four/street.tscn", "res://features/phase_five/street.tscn"]:
		var street := (load(path) as PackedScene).instantiate() as Node2D
		root.add_child(street)
		await process_frame
		var ground: Node2D = street.get_node("Scenery/Ground")
		var sidewalk: TileMapLayer = ground.get_node("Sidewalk")
		var pavement := Rect2(sidewalk.global_position, Vector2(1056, 96))
		_check(sidewalk.get_used_cells().size() == 44 and not sidewalk.collision_enabled, "Sidewalk must span two walkable rows across the street.")
		_check(is_equal_approx(ground.get_node("Asphalt").global_position.y, pavement.end.y), "Asphalt must begin exactly at the sidewalk's lower edge.")
		_check(pavement.has_point(street.get_node("Scenery/Pole").global_position), "Lamp base must stand on the sidewalk in " + path)
		var tob: AnimatedSprite2D = street.get_node("Interactions/Tob/Visual")
		var frame_size := tob.sprite_frames.get_frame_texture(tob.animation, tob.frame).get_size()
		var tob_bounds: Rect2 = tob.global_transform * Rect2(tob.offset - frame_size * 0.5, frame_size)
		_check(pavement.has_point(Vector2(tob_bounds.get_center().x, tob_bounds.end.y - 1)), "Standing and resting Tob must have their feet on the sidewalk in " + path)
		var house: Sprite2D = street.get_node("Scenery/HouseBuilding/Visual")
		var house_bounds: Rect2 = house.global_transform * house.get_rect()
		_check(house_bounds.end.y <= pavement.position.y, "House must remain entirely above the sidewalk.")
		var details: TileMapLayer = ground.get_node("GrassDetails")
		for cell in details.get_used_cells():
			var bottom: float = details.global_position.y + (cell.y + 1) * 48
			_check(bottom <= pavement.position.y, "Grass details must not cross onto the sidewalk.")
		street.queue_free()
		await process_frame
	if not _failed:
		print("PASS: shared sidewalk coverage, asphalt alignment, standing/resting Tob, lamp base, house separation and grass details in all five street variants.")
	quit(1 if _failed else 0)
