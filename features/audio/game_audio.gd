extends Node
## Persistent soundtrack; phase controllers only report their presentation context.
@export var fade_seconds := 0.8
@export var music_volume_db := -16.0
@export var rain_volume_db := -10.0
@export var birds_volume_db := -13.0
@onready var music: AudioStreamPlayer = $Music
@onready var rain: AudioStreamPlayer = $Rain
@onready var birds: AudioStreamPlayer = $Birds
var _phase := 0
var _enabled: Dictionary[StringName, bool] = {}
var _fades: Dictionary[StringName, Tween] = {}

func _ready() -> void:
	set_phase(0)

func _exit_tree() -> void:
	stop_all()

func stop_all() -> void:
	for fade: Tween in _fades.values():
		fade.kill()
	_fades.clear()
	_enabled.clear()
	music.stop()
	rain.stop()
	birds.stop()

func set_phase(number: int) -> void:
	_phase = number
	_set_track(music, number != 3, music_volume_db)
	_set_track(rain, number == 3, rain_volume_db)
	set_plaza_active(false)

func set_plaza_active(active: bool) -> void:
	_set_track(birds, active and _phase == 2, birds_volume_db)

func _set_track(player: AudioStreamPlayer, enabled: bool, target_db: float) -> void:
	# Re-entering a menu or changing area must not restart the current track.
	if _enabled.has(player.name) and _enabled[player.name] == enabled:
		return
	_enabled[player.name] = enabled
	if _fades.has(player.name):
		_fades[player.name].kill()
	if enabled and not player.playing:
		player.volume_db = -80.0
		player.play()
	if not enabled and not player.playing:
		return
	var fade := create_tween()
	_fades[player.name] = fade
	fade.tween_property(player, "volume_db", target_db if enabled else -80.0, fade_seconds)
	if not enabled:
		fade.tween_callback(player.stop)
