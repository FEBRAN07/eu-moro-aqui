extends SceneTree
var _failed := false
var _space: PhysicsDirectSpaceState2D
var _feet: Shape2D
var _offset: Vector2

func _initialize() -> void:
	call_deferred("_run")

func _check(condition: bool, message: String) -> void:
	if not condition:
		_failed = true
		push_error(message)

func _blocked(point: Vector2) -> bool:
	var query := PhysicsShapeQueryParameters2D.new()
	query.shape = _feet
	query.transform = Transform2D(0, point + _offset)
	query.collision_mask = 1
	return not _space.intersect_shape(query, 1).is_empty()

func _run() -> void:
	var clinic: EMAEnvironment = load("res://features/phase_four/clinic.tscn").instantiate()
	root.add_child(clinic)
	var player: Node = load("res://features/player/player.tscn").instantiate()
	_feet = player.get_node("Feet").shape
	_offset = player.get_node("Feet").position
	player.free()
	await physics_frame
	await physics_frame
	_space = clinic.get_world_2d().direct_space_state
	var scenery: Node2D = clinic.get_node("Scenery")
	_check(scenery.texture_filter == CanvasItem.TEXTURE_FILTER_NEAREST, "Clinic must preserve pixel art.")
	var floor_layer: TileMapLayer = scenery.get_node("Floor")
	_check(floor_layer.scale == Vector2(3, 3) and not floor_layer.collision_enabled, "16px floor tiles must render at 48px and remain walkable.")
	var examined: Dictionary = {}
	for cell in floor_layer.get_used_cells():
		var coords := floor_layer.get_cell_atlas_coords(cell)
		if examined.has(coords): continue
		examined[coords] = true
		var atlas := floor_layer.tile_set.get_source(0) as TileSetAtlasSource
		var region := atlas.get_tile_texture_region(coords)
		var pixels := atlas.texture.get_image()
		var opaque := true
		for y in range(region.position.y, region.end.y):
			for x in range(region.position.x, region.end.x): opaque = opaque and pixels.get_pixel(x, y).a == 1.0
		_check(opaque, "Clinic floor must have no transparent holes: %s." % coords)
	for prop in scenery.get_children():
		var visual := prop.get_node_or_null("Visual") as Sprite2D
		if visual:
			var atlas := visual.texture as AtlasTexture
			_check(atlas != null and Rect2(Vector2.ZERO, atlas.atlas.get_size()).encloses(atlas.region), "Clinic props must have valid atlas regions.")
	var table: Node2D = scenery.get_node("ExamTable")
	_check(table.position.distance_to(Vector2(432, 384)) < 40, "Exam table must occupy the room center.")
	var desk: Node2D = scenery.get_node("VeterinarianDesk")
	_check(desk.position.x > 600 and desk.position.y < 280, "Veterinarian's desk must occupy the upper-right corner.")
	_check(_blocked(table.position) and _blocked(Vector2(680, 240)), "Exam table and desk must block the player.")
	_check(not _blocked(clinic.spawn.position) and not _blocked(clinic.get_node("Interactions/Mother").position), "Player and adult must remain outside furniture.")
	_check(clinic.get_node("Interactions/Tob").position.distance_to(table.position) < 32, "Tob must be presented on the exam table.")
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
			grid.set_point_solid(cell, not clinic.walk_bounds.has_point(point) or _blocked(point))
	var start := Vector2i(((clinic.spawn.position - grid.offset) / grid.cell_size).round())
	for target: EMAInteractable in clinic.interactions.get_children():
		var reachable := false
		for y in range(16):
			for x in range(32):
				var cell := Vector2i(x, y)
				if not grid.is_point_solid(cell) and clinic.target_at(grid.get_point_position(cell)) == target and not grid.get_id_path(start, cell).is_empty():
					reachable = true
					break
			if reachable: break
		_check(reachable, "Clinic interaction must remain reachable around the new furniture: %s." % target.name)
	clinic.set_active(false)
	await physics_frame
	await physics_frame
	_check(not _blocked(table.position), "Inactive clinic furniture must leave the physics world.")
	clinic.queue_free()
	await process_frame
	if not _failed:
		print("PASS: hospital atlas, opaque floors, central exam table, upper-right desk, furniture collision, reachable actors/exit and inactive physics.")
	quit(1 if _failed else 0)
