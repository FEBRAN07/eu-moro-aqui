extends SceneTree
## Furniture must block movement while every phase-specific action stays reachable.
var _failed := false
var _space: PhysicsDirectSpaceState2D
var _feet: Shape2D
var _feet_offset: Vector2

func _initialize() -> void:
	call_deferred("_run")

func _check(condition: bool, message: String) -> void:
	if not condition:
		_failed = true
		push_error(message)

func _blocked(point: Vector2) -> bool:
	var query := PhysicsShapeQueryParameters2D.new()
	query.shape = _feet
	query.transform = Transform2D(0, point + _feet_offset)
	query.collision_mask = 1
	return not _space.intersect_shape(query, 1).is_empty()

func _run() -> void:
	var player: Node = load("res://features/player/player.tscn").instantiate()
	_feet = player.get_node("Feet").shape
	_feet_offset = player.get_node("Feet").position
	player.free()
	for path: String in ["res://features/environments/house.tscn", "res://features/phase_two/house.tscn", "res://features/phase_three/house.tscn", "res://features/phase_four/house.tscn", "res://features/phase_five/house.tscn"]:
		var house: EMAEnvironment = load(path).instantiate()
		root.add_child(house)
		await physics_frame
		await physics_frame
		_space = house.get_world_2d().direct_space_state
		var interior: Node2D = house.get_node("Scenery/Interior")
		_check(not interior.get_node("StandaloneCamera").enabled, "Decor preview camera must not compete with the phase/environment camera.")
		_check(interior.texture_filter == CanvasItem.TEXTURE_FILTER_NEAREST, "Interior must preserve pixel art.")
		_check(interior.get_node("Floor") is TileMapLayer and interior.get_node("Walls") is TileMapLayer, "Floor and walls must remain editable tile layers.")
		var floor_layer: TileMapLayer = interior.get_node("Floor")
		var examined: Dictionary = {}
		for cell in floor_layer.get_used_cells():
			var coords := floor_layer.get_cell_atlas_coords(cell)
			if examined.has(coords): continue
			examined[coords] = true
			var source := floor_layer.tile_set.get_source(floor_layer.get_cell_source_id(cell)) as TileSetAtlasSource
			var region := source.get_tile_texture_region(coords)
			var pixels := source.texture.get_image()
			var opaque := true
			for y in range(region.position.y, region.end.y):
				for x in range(region.position.x, region.end.x):
					opaque = opaque and pixels.get_pixel(x, y).a == 1.0
			_check(opaque, "Floor tiles must have no transparent holes: %s." % coords)
		for prop in interior.get_children():
			var visual := prop.get_node_or_null("Visual") as Sprite2D
			if visual:
				var texture := visual.texture as AtlasTexture
				_check(texture != null and Rect2(Vector2.ZERO, texture.atlas.get_size()).encloses(texture.region), "Every prop must use a valid atlas crop.")
		_check(not _blocked(house.spawn.position), "House spawn must be clear.")
		var exit_visual: Sprite2D = interior.get_node("ExitDoor/Visual")
		var exit_point: EMAInteractable = house.get_node("Interactions/Door")
		_check(interior.get_node("ExitDoor").position.x == 408 and exit_point.position == Vector2(408, 552), "Door and interaction must align with the center of the south-wall opening.")
		_check(is_equal_approx(interior.get_node("ExitDoor").position.y + exit_visual.texture.get_height() / 2, 624), "Door base must align with the bottom of the south wall.")
		for x in range(16):
			_check(interior.get_node("Walls").get_cell_source_id(Vector2i(x, 10)) >= 0, "The wall behind the door must have no empty cells or side gaps.")
		var wall_left: StaticBody2D = interior.get_node("SouthWallLeft")
		var wall_right: StaticBody2D = interior.get_node("SouthWallRight")
		var left_edge: float = wall_left.position.x + wall_left.get_node("Collision").shape.size.x / 2
		var right_edge: float = wall_right.position.x - wall_right.get_node("Collision").shape.size.x / 2
		_check(left_edge == 360 and right_edge == 456, "Physical doorway must match the 96-pixel door, without wider gaps on either side.")
		_check(not exit_point.get_node("Token").visible and not exit_point.get_node("Outline").visible and not exit_point.get_node("Icon").visible, "Placeholder markers must not cover the door sprite.")
		_check(not _blocked(exit_point.position), "Door interaction must remain reachable through the opening.")
		_check(_blocked(Vector2(234, 244)), "Living-room sofa must block the player.")
		_check(_blocked(Vector2(528, 260)), "Kitchen counter must block the player.")
		_check(not _blocked(Vector2(624, 340)), "Food must be approachable from the front of the kitchen.")
		_check(not _blocked(Vector2(570, 400)) and not _blocked(Vector2(234, 348)), "Adult and sheltered Tob positions must stay clear.")
		_check(interior.get_node("Sofa").position.x < 400 and interior.get_node("Sofa").position.y < 300, "Living room must occupy the upper-left corner.")
		_check(interior.get_node("Rug").position.x < 400 and interior.get_node("Counter528").position.x >= 480, "Rug belongs to the living room; kitchen belongs on the right.")
		for item_name in ["Leftovers", "Food", "Water"]:
			_check(house.get_node("Interactions/" + item_name).position.x >= 480, "Food and water interactions must move with the kitchen.")
		var grid := AStarGrid2D.new()
		grid.region = Rect2i(0, 0, 32, 16)
		grid.cell_size = Vector2(24, 24)
		grid.offset = Vector2(60, 204)
		grid.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_NEVER
		grid.update()
		for y in range(16):
			for x in range(32):
				var cell := Vector2i(x, y)
				var point := grid.get_point_position(cell)
				grid.set_point_solid(cell, not house.walk_bounds.has_point(point) or _blocked(point))
		var start := Vector2i(((house.spawn.position - grid.offset) / grid.cell_size).round())
		for target: EMAInteractable in house.interactions.get_children():
			if not target.visible or not target.available:
				continue
			var reachable := false
			for y in range(16):
				for x in range(32):
					var cell := Vector2i(x, y)
					var point := grid.get_point_position(cell)
					if not grid.is_point_solid(cell) and house.target_at(point) == target and not grid.get_id_path(start, cell).is_empty():
						reachable = true
						break
				if reachable: break
			_check(reachable, "%s: %s must be reachable from spawn around the furniture." % [path, target.name])
		house.set_active(false)
		await physics_frame
		await physics_frame
		_check(not _blocked(Vector2(234, 244)) and not _blocked(Vector2(528, 260)), "Inactive interior furniture must leave the physics world.")
		house.queue_free()
		await process_frame
	var preview: Node = load("res://features/environments/house_interior.tscn").instantiate()
	root.add_child(preview)
	await process_frame
	_check(preview.get_node("StandaloneCamera").enabled, "Direct F6 preview must enable its fitted camera.")
	preview.queue_free()
	await process_frame
	if not _failed:
		print("PASS: editable interior in all five phases, atlas crops, furniture collisions, clear actor/exit positions and reachable interactions.")
	quit(1 if _failed else 0)
