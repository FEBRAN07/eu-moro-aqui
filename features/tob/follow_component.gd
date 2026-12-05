extends Node
class_name EMAFollowComponent
## Optional presentation/motion component; it does not own phase progress.
@export var actor: Node2D
@export var target: Node2D
@export var speed := 270.0
@export var stop_distance := 80.0
## Direction Tob's artwork faces when not flipped (the sprites face right).
@export var faces_right := true
var following := false
 
func _sprite() -> AnimatedSprite2D:
	if not is_instance_valid(actor):
		return null
	return actor.get_node_or_null("%Visual") as AnimatedSprite2D
 
func face_towards(dx: float) -> void:
	var spr := _sprite()
	if spr != null and absf(dx) > 0.5:
		spr.flip_h = (dx < 0.0) == faces_right
 
func reset_facing() -> void:
	var spr := _sprite()
	if spr != null:
		spr.flip_h = false
 
func _physics_process(delta: float) -> void:
	if following and is_instance_valid(actor) and is_instance_valid(target):
		var distance := actor.global_position.distance_to(target.global_position)
		if distance > stop_distance:
			face_towards(target.global_position.x - actor.global_position.x)
			actor.global_position = actor.global_position.move_toward(target.global_position, minf(speed * delta, distance - stop_distance))
 
