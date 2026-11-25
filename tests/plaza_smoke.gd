extends SceneTree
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
	var plaza: EMAEnvironment = load("res://features/phase_two/plaza.tscn").instantiate()
	root.add_child(plaza)
	var player: Node = load("res://features/player/player.tscn").instantiate()
	_feet = player.get_node("Feet").shape
	_feet_offset = player.get_node("Feet").position
	player.free()
	await physics_frame
	await physics_frame
	_space = plaza.get_world_2d().direct_space_state
	var scenery: Node2D = plaza.get_node("Scenery")
	var grass: TileMapLayer = scenery.get_node("Grass")
	var sand: TileMapLayer = scenery.get_node("SandPath")
	_check(scenery.texture_filter == CanvasItem.TEXTURE_FILTER_NEAREST, "Plaza must preserve pixel art.")
	_check(grass.scale == Vector2(3, 3) and sand.scale == Vector2(3, 3), "Native 16px ground must occupy 48px world cells.")
	_check(not grass.collision_enabled and not sand.collision_enabled, "Sand and grass must remain walkable.")
	_check(sand.tile_set.get_terrain_name(0, 0) == "Caminho de areia", "Sand must remain paintable as a terrain in the editor.")
	var waypoints: Array[Vector2] = [plaza.get_node("Interactions/Exit").position, plaza.spawn.position]
	for point: Marker2D in plaza.get_node("Route").get_children():
		waypoints.append(point.position)
		var cell := sand.local_to_map(sand.to_local(point.global_position))
		_check(sand.get_cell_source_id(cell) >= 0 and sand.get_cell_tile_data(cell).terrain == 0, "Every numbered route marker must lie on sand.")
	for index in range(waypoints.size() - 1):
		var start := waypoints[index]
		var end := waypoints[index + 1]
		for step in range(65):
			var point := start.lerp(end, step / 64.0)
			_check(not _blocked(point), "The route must leave room for the player's feet: %s." % point)
	_check(not _blocked(plaza.spawn.position) and not _blocked(plaza.get_node("%Tob").position), "Player and Tob must spawn outside obstacles.")
	_check(_blocked(Vector2(444, 396)), "The fountain basin must block the player.")
	_check(_blocked(Vector2(95, 192)), "Tree trunks must have collision at their base.")
	var fountain: Sprite2D = scenery.get_node("Fountain/Visual")
	_check(fountain.texture is AtlasTexture and fountain.texture.region == Rect2(133, 4, 38, 28), "Central fountain must use the requested Cozy Town sprite.")
	var clear_center := Rect2(300, 240, 400, 280)
	for prop in scenery.get_node("BorderDecor").get_children():
		var visual: Sprite2D = prop.get_node("Visual")
		var texture := visual.texture as AtlasTexture
		_check(texture != null and Rect2(Vector2.ZERO, texture.atlas.get_size()).encloses(texture.region), "Border props must use valid atlas crops.")
		var bounds := visual.get_global_transform() * visual.get_rect()
		_check(not clear_center.intersects(bounds), "Border vegetation must leave the central play region clean: %s." % prop.name)
	plaza.set_active(false)
	await physics_frame
	await physics_frame
	_check(not _blocked(Vector2(444, 396)), "Hidden plaza obstacles must leave the physics world.")
	plaza.queue_free()
	await process_frame
	if not _failed:
		print("PASS: plaza terrain, sand route, clear player/Tob spawns, walkable course, central fountain, border vegetation and inactive collisions.")
	quit(1 if _failed else 0)
