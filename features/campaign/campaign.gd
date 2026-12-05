extends Node2D
## Session owner: retains affection and world changes across phases.
@export var phases: Array[PackedScene] = []
@export var street_background: Texture2D
@export var doghouse_background: Texture2D
@onready var transition: EMATransition = %CampaignTransition
var current_phase: Node
var phase_index := 0
var total_affection := 0
var doghouse_built := false
var _pending_index := 0
var _changing := false
 
func _ready() -> void:
	assert(not phases.is_empty())
	transition.covered.connect(_swap_phase)
	transition.finished.connect(_enable_phase)
	_load_phase()
 
func _load_phase() -> void:
	current_phase = phases[phase_index].instantiate()
	current_phase.continue_on_complete = true
	current_phase.completion_button_text = "Próxima fase" if phase_index < phases.size() - 1 else "Voltar ao título"
	if phase_index > 0:
		current_phase.starting_affection = total_affection
	current_phase.next_phase_requested.connect(_request_next)
	current_phase.phase_completed.connect(_record_reward)
	if current_phase.has_signal("doghouse_assembled"):
		current_phase.doghouse_assembled.connect(_remember_doghouse)
	if doghouse_built:
		var presenter: EMACutscene = current_phase.get_node("%Cutscene")
		presenter.background_replacements[street_background] = doghouse_background
	# Only phases that declare `has_doghouse` (4 and 5) make the doghouse solid.
	# Phase 3 builds it, but the collider stays off there.
	if "has_doghouse" in current_phase:
		current_phase.has_doghouse = doghouse_built
	if _changing:
		current_phase.process_mode = Node.PROCESS_MODE_DISABLED
	add_child(current_phase)
	var street: EMAEnvironment = current_phase.get_node("%Street")
	street.get_node("Scenery/Doghouse").visible = doghouse_built
 
func _remember_doghouse() -> void:
	doghouse_built = true
 
func _record_reward(points: int) -> void:
	# Assign the total, rather than accumulating signals that could be repeated.
	total_affection = points + (current_phase.starting_affection if phase_index > 0 else 0)
 
func _request_next() -> void:
	if _changing:
		return
	_changing = true
	_pending_index = phase_index + 1
	current_phase.process_mode = Node.PROCESS_MODE_DISABLED
	transition.play()
 
func _swap_phase() -> void:
	if _pending_index >= phases.size():
		var error := get_tree().change_scene_to_file("res://features/menu/MenuPrincipal.tscn")
		if error != OK:
			push_error("Não foi possível voltar à tela de título.")
		return
	remove_child(current_phase)
	current_phase.queue_free()
	phase_index = _pending_index
	_load_phase()
 
func _enable_phase() -> void:
	current_phase.process_mode = Node.PROCESS_MODE_INHERIT
	_changing = false
 
