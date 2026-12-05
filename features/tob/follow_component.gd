extends Node
class_name EMAFollowComponent
## Optional presentation/motion component; it does not own phase progress.
@export var actor: Node2D
@export var target: Node2D
@export var speed := 270.0
@export var stop_distance := 80.0
## Direction Tob's idle artwork faces when not flipped.
@export var faces_right := true
## Both the supplied walking frames and idle artwork face right.
@export var walk_faces_right := true
var following := false:
	set(value):
		following = value
		if not value:
			_update_motion_animation(false)
var _facing_dx := 0.0
 
func _sprite() -> AnimatedSprite2D:
	if not is_instance_valid(actor):
		return null
	return actor.get_node_or_null("%Visual") as AnimatedSprite2D
 
func face_towards(dx: float) -> void:
	var spr := _sprite()
	if spr != null and absf(dx) > 0.5:
		_facing_dx = dx
		var artwork_faces_right := walk_faces_right if spr.animation == &"walk" else faces_right
		spr.flip_h = (dx < 0.0) == artwork_faces_right
 
func reset_facing() -> void:
	_facing_dx = 0.0
	var spr := _sprite()
	if spr != null:
		spr.flip_h = false
 
func _physics_process(delta: float) -> void:
	var moving := false
	if following and is_instance_valid(actor) and is_instance_valid(target):
		var distance := actor.global_position.distance_to(target.global_position)
		if distance > stop_distance:
			moving = delta > 0.0 and speed > 0.0
			_update_motion_animation(moving)
			face_towards(target.global_position.x - actor.global_position.x)
			actor.global_position = actor.global_position.move_toward(target.global_position, minf(speed * delta, distance - stop_distance))
	if not moving:
		_update_motion_animation(false)

func _update_motion_animation(moving: bool) -> void:
	var spr := _sprite()
	if spr == null or spr.sprite_frames == null:
		return
	var next_animation: StringName = &"walk" if moving else &"idle"
	# Leave authored sad/sick poses alone when Tob is not following anyone.
	if not moving and spr.animation != &"walk":
		return
	if spr.sprite_frames.has_animation(next_animation) and spr.sprite_frames.get_frame_count(next_animation) > 0:
		if spr.animation != next_animation or not spr.is_playing():
			spr.play(next_animation)
			face_towards(_facing_dx)
 
