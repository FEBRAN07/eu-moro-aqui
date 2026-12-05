extends Node2D
class_name EMATouchNavigation
## Screen-independent, collision-aware paths. No navigation data lives in a phase.
const CELL_SIZE := 24.0
@onready var actor: CharacterBody2D = get_parent()
@onready var feet: CollisionShape2D = actor.get_node("Feet")
var _grid: AStarGrid2D
var _bounds := Rect2()
var _path := PackedVector2Array()
var _waypoint := 0
var _stuck_seconds := 0.0

func invalidate() -> void:
	_grid = null
	clear()

func clear() -> void:
	_path.clear()
	_waypoint = 0
	_stuck_seconds = 0.0
	queue_redraw()

func is_moving() -> bool:
	return _waypoint < _path.size()

func set_destination(point: Vector2, bounds: Rect2) -> void:
	clear()
	if bounds != _bounds:
		_grid = null
	_bounds = bounds
	point = point.clamp(bounds.position, bounds.end - Vector2(0.1, 0.1))
	var start := actor.global_position
	# Most ground taps need one shape sweep, rather than building/searching a grid.
	if _can_travel(start, point) and not _blocked(point):
		_path.append(point)
		return
	if _grid == null:
		_build_grid()
	var start_cell := _nearest_free(start, true)
	var goal_cell := _nearest_free(point)
	if start_cell.x < 0 or goal_cell.x < 0:
		return
	var raw_path := _grid.get_point_path(start_cell, goal_cell, true)
	if raw_path.is_empty():
		return
	if not _blocked(point) and _can_travel(raw_path[-1], point):
		raw_path.append(point)
	# Smooth the grid's orthogonal route using the actual player's swept shape.
	var anchor := start
	var index := 0
	while index < raw_path.size():
		var next := -1
		for candidate in range(raw_path.size() - 1, index - 1, -1):
			if _can_travel(anchor, raw_path[candidate]):
				next = candidate
				break
		if next < 0:
			break
		_path.append(raw_path[next])
		anchor = raw_path[next]
		index = next + 1

func get_velocity(speed: float, delta: float) -> Vector2:
	queue_redraw()
	while is_moving() and actor.global_position.distance_to(_path[_waypoint]) <= 2.0:
		_waypoint += 1
	if not is_moving() or delta <= 0.0:
		clear()
		return Vector2.ZERO
	var offset := _path[_waypoint] - actor.global_position
	return offset.limit_length(speed * delta) / delta

func check_progress(previous: Vector2, delta: float) -> void:
	if not is_moving():
		return
	_stuck_seconds = _stuck_seconds + delta if previous.distance_to(actor.global_position) < 0.1 else 0.0
	if _stuck_seconds > 0.25:
		# An obstacle may have changed since the cached route was built.
		invalidate()

func _can_travel(from: Vector2, to: Vector2) -> bool:
	var transform := actor.global_transform
	transform.origin = from
	return not actor.test_move(transform, to - from)

func _blocked(point: Vector2) -> bool:
	var query := PhysicsShapeQueryParameters2D.new()
	query.shape = feet.shape
	query.transform = feet.global_transform
	query.transform.origin = point + feet.global_position - actor.global_position
	query.collision_mask = actor.collision_mask
	query.exclude = [actor.get_rid()]
	query.collide_with_areas = false
	return not actor.get_world_2d().direct_space_state.intersect_shape(query, 1).is_empty()

func _build_grid() -> void:
	_grid = AStarGrid2D.new()
	_grid.region = Rect2i(Vector2i.ZERO, Vector2i((_bounds.size / CELL_SIZE).ceil()))
	_grid.cell_size = Vector2.ONE * CELL_SIZE
	_grid.offset = _bounds.position + Vector2.ONE * CELL_SIZE * 0.5
	_grid.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_NEVER
	_grid.update()
	for y in _grid.region.size.y:
		for x in _grid.region.size.x:
			var cell := Vector2i(x, y)
			var point := _grid.get_point_position(cell)
			_grid.set_point_solid(cell, not _bounds.has_point(point) or _blocked(point))

func _nearest_free(point: Vector2, reachable_from_actor := false) -> Vector2i:
	var nearest := Vector2i(-1, -1)
	var distance := INF
	for y in _grid.region.size.y:
		for x in _grid.region.size.x:
			var cell := Vector2i(x, y)
			if _grid.is_point_solid(cell):
				continue
			var position := _grid.get_point_position(cell)
			var candidate := point.distance_squared_to(position)
			if candidate < distance and (not reachable_from_actor or _can_travel(actor.global_position, position)):
				distance = candidate
				nearest = cell
	return nearest

func _draw() -> void:
	if is_moving():
		var point := to_local(_path[-1])
		draw_arc(point, 12.0, 0, TAU, 24, Color(1, 0.89, 0.5, 0.9), 2.0)
		draw_circle(point, 3.0, Color(1, 0.89, 0.5, 0.9))
