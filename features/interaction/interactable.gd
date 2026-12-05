@tool
extends Node2D
class_name EMAInteractable

@export var action_id: StringName = &"food"
@export var title := "Pote de ração":
	set(value):
		title = value
		if is_node_ready():
			%Title.text = value
@export var radius := 68.0
var available := true

func _ready() -> void:
	%Title.text = title

func set_available(value: bool, dim_when_unavailable := false) -> void:
	available = value
	modulate = Color.WHITE if (value or not dim_when_unavailable) else Color(0.6, 0.6, 0.6)
	%Indicator.visible = value

func set_character(character: StringName, anim_name: StringName = &"idle") -> void:
	var mother_spr := get_node_or_null("MotherSprite") as AnimatedSprite2D
	var doc_spr := get_node_or_null("DocSprite") as AnimatedSprite2D
	var show_mother := character == &"mother"

	if mother_spr != null:
		mother_spr.visible = show_mother
		mother_spr.modulate = Color.WHITE
		if show_mother and mother_spr.sprite_frames != null and mother_spr.sprite_frames.has_animation(anim_name):
			mother_spr.play(anim_name)

	if doc_spr != null:
		doc_spr.visible = not show_mother
		doc_spr.modulate = Color.WHITE
		if not show_mother and doc_spr.sprite_frames != null and doc_spr.sprite_frames.has_animation(anim_name):
			doc_spr.play(anim_name)

func is_near(point: Vector2) -> bool:
	return available and global_position.distance_to(point) < radius
