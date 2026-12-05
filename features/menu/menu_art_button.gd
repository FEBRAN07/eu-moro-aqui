extends TextureButton
## Preserve the team's button artwork while giving mouse and keyboard feedback.

func _ready() -> void:
	mouse_entered.connect(_refresh)
	mouse_exited.connect(_refresh)
	focus_entered.connect(_refresh)
	focus_exited.connect(_refresh)
	button_down.connect(_refresh)
	button_up.connect(_refresh)

func _refresh() -> void:
	self_modulate = Color(0.8, 0.8, 0.8) if is_pressed() else Color(1.15, 1.15, 1.15) if is_hovered() or has_focus() else Color.WHITE
	queue_redraw()

func _draw() -> void:
	if has_focus():
		draw_rect(Rect2(Vector2(-4, -4), size + Vector2(8, 8)), Color(1, 0.91, 0.66), false, 2)
