extends Node
## Session appearance selection. Shared SpriteFrames are presentation data only.
signal appearance_changed(frames: SpriteFrames)

const APPEARANCES: Array[SpriteFrames] = [
	preload("res://features/player/appearances/brancoLoiro.tres"),
	preload("res://features/player/appearances/brancaLoira.tres"),
	preload("res://features/player/appearances/brancaPreto.tres"),
	preload("res://features/player/appearances/brancaRuiva.tres"),
	preload("res://features/player/appearances/brancoPreto.tres"),
	preload("res://features/player/appearances/brancoRuivo.tres"),
	preload("res://features/player/appearances/negraLoira.tres"),
	preload("res://features/player/appearances/negraPreto.tres"),
	preload("res://features/player/appearances/negraRuiva.tres"),
	preload("res://features/player/appearances/negroLoiro.tres"),
	preload("res://features/player/appearances/negroPreto.tres"),
	preload("res://features/player/appearances/negroRuivo.tres"),
	preload("res://features/player/appearances/pardaLoira.tres"),
	preload("res://features/player/appearances/pardaPreto.tres"),
	preload("res://features/player/appearances/pardaRuiva.tres"),
	preload("res://features/player/appearances/pardoLoiro.tres"),
	preload("res://features/player/appearances/pardoPreto.tres"),
	preload("res://features/player/appearances/pardoRuivo.tres"),
]
var _index := 0
var selected_index: int:
	get: return _index

func count() -> int:
	return APPEARANCES.size()

func get_frames() -> SpriteFrames:
	return APPEARANCES[_index]

func choose(index: int) -> void:
	var next := wrapi(index, 0, count())
	if next == _index:
		return
	_index = next
	appearance_changed.emit(get_frames())

func step(direction: int) -> void:
	choose(_index + direction)
