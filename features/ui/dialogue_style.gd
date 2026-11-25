extends RefCounted
class_name EMADialogueStyle
## Shared speaker styling for gameplay dialogue and visual-novel scenes.

static func variation_for(speaker: String) -> StringName:
	match speaker.strip_edges().to_lower():
		"criança", "crianca": return &"ChildDialoguePanel"
		"mãe", "mae": return &"MotherDialoguePanel"
		_: return &""
