extends Node2D
## Care decisions are phase-owned; no child chooses a diagnosis or medication dose.
signal affection_changed(total: int)
signal phase_completed(affection: int)
signal next_phase_requested
enum State { INTRO, TRAVEL, EXPLORE, CHOICE, FEEDBACK, COMPLETE }
@export var content: EMAPhaseFourContent
@export var starting_affection := 0
@export var has_doghouse := false
@export var completion_button_text := "Jogar novamente"
@export var continue_on_complete := false
@onready var street: EMAEnvironment = %Street
@onready var house: EMAEnvironment = %House
@onready var clinic: EMAEnvironment = %Clinic
@onready var player: EMAPlayer = %Player
@onready var ui: EMAPhaseUI = %PhaseUI
@onready var cutscene: EMACutscene = %Cutscene
@onready var transition: EMATransition = %Transition
@onready var howl: AudioStreamPlayer = %Howl
@onready var water_bowl: Sprite2D = street.get_node_or_null("%WaterBowl")
@onready var doghouse: Node2D = street.find_child("Doghouse", true, false)
@onready var doghouse_collider: CollisionShape2D = doghouse.find_child("CollisionShape2D", true, false) if doghouse else null
@onready var street_mother: EMAInteractable = street.get_node("%Mother")
@onready var street_tob: Node = street.get_node_or_null("%Tob")
@onready var clinic_tob: Node = clinic.get_node_or_null("%Tob")
var state := State.INTRO
var affection := 0
var has_water := false
var water_offered := false
var veterinary_guidance := false
var adult_accompanies := false
var _talked_to_mother := false
var _has_howled := false
var _choice_context: StringName
var _active_area: EMAEnvironment
var _pending_area: EMAEnvironment
var _intro_transition := false
var _street_mother_default_title := ""
 
func _ready() -> void:
	GameAudio.set_phase(4)
	assert(content != null and content.intro_cutscene != null and content.intro_cutscene.is_valid())
	_street_mother_default_title = street_mother.title
	player.interaction_requested.connect(_interact)
	ui.interaction_requested.connect(player.request_interaction)
	ui.pause_requested.connect(player.cancel_navigation)
	player.interaction_hint_changed.connect(ui.update_interaction_hint)
	ui.advance_requested.connect(_advance)
	ui.choice_selected.connect(_choose)
	cutscene.finished.connect(_finish_intro)
	transition.covered.connect(_on_covered)
	transition.finished.connect(_resume)
	ui.configure_phase("FASE 4", "Cuide de Tob.", "Tob parece doente. Peça ajuda a um adulto e a um veterinário.")
	_restart()
 
func _restart() -> void:
	state = State.INTRO
	affection = 0
	has_water = false
	water_offered = false
	veterinary_guidance = false
	adult_accompanies = false
	_talked_to_mother = false
	_has_howled = false
	_intro_transition = false
	_active_area = null
	_choice_context = &""
	if water_bowl != null:
		water_bowl.hide()
	_apply_doghouse_state()
	street_mother.title = _street_mother_default_title
	street_mother.hide()
	street_mother.set_available(false, false)
	street_mother.set_character(&"mother", &"idle")
	_sync_area_interactions(street)
	_sync_area_interactions(house)
	_sync_area_interactions(clinic)
	_set_tob_animation(&"sick")
	house.set_item_available(&"water", true)
	howl.stop()

	for area in [street, house, clinic]:
		area.set_active(false)
	player.set_enabled(false)
	player.walk_bounds = street.walk_bounds
	player.position = Vector2(445, 430)
	player.hide()
	ui.hide_message()
	ui.hide()
	cutscene.play(content.intro_cutscene)
 
func set_doghouse_built(built: bool) -> void:
	has_doghouse = built
	_apply_doghouse_state()
 
func _apply_doghouse_state() -> void:
	if doghouse != null:
		doghouse.visible = has_doghouse
	if doghouse_collider != null:
		doghouse_collider.set_deferred("disabled", not has_doghouse)
 
func _physics_process(_delta: float) -> void:
	if state == State.EXPLORE:
		var target := _active_area.target_at(player.global_position)
		if _is_blocked_target(target):
			target = null
		player.set_prompt(target.title if target else "")
 
func _finish_intro() -> void:
	if state == State.INTRO:
		_intro_transition = true
		_travel(street)
 
func _travel(area: EMAEnvironment) -> void:
	_pending_area = area
	state = State.TRAVEL
	player.set_enabled(false)
	ui.hide_message()
	transition.play()
 
func _on_covered() -> void:
	for area in [street, house, clinic]:
		area.set_active(area == _pending_area)
	_active_area = _pending_area
	player.walk_bounds = _active_area.walk_bounds
	$WorldCamera.frame_environment(_active_area)
	player.global_position = _active_area.spawn.global_position
	_sync_area_interactions(_active_area)
	_apply_doghouse_state()
	if state != State.COMPLETE:
		_set_tob_animation(&"sick")
	if _intro_transition:
		_intro_transition = false
		cutscene.dismiss()
		player.position = Vector2(445, 430)
		player.show()
		ui.show()
	_refresh_ui()
 
func _resume() -> void:
	state = State.EXPLORE
	ui.hide_message()
	player.set_enabled(true)
	if _active_area != null:
		_sync_area_interactions(_active_area)
	if state != State.COMPLETE:
		_set_tob_animation(&"sick")
	if not _has_howled and _active_area == street:
		_has_howled = true
		howl.play()
	_refresh_ui()
 
func _interact() -> void:
	if state != State.EXPLORE:
		return
	var target := _active_area.target_at(player.global_position)
	if target == null or _is_blocked_target(target):
		return
	match target.action_id:
		&"door": _travel(house if _active_area == street else street)
		&"exit_clinic": _travel(street)
		&"clinic":
			if adult_accompanies:
				_travel(clinic)
			else:
				_feedback("Chame um adulto", "Entre na casa e fale com a mãe para levar Tob ao veterinário com segurança.")
		&"water":
			has_water = true
			target.set_available(false, true)
			_feedback("Você pegou água limpa", content.water_picked)
		&"adult": _show_adult_choices()
		&"vet":
			if adult_accompanies:
				if target.has_method("set_character"):
					target.set_character(&"doc", &"idle")
				_complete(2, content.vet_result)
			else:
				_feedback("Precisamos de um responsável", "Chame um adulto para acompanhar a avaliação de Tob e as orientações do veterinário.")
		&"tob":
			if _active_area == clinic:
				_feedback("Tob aguarda avaliação", "Fale com o veterinário para que Tob seja examinado e receba os cuidados necessários.")
			else:
				_choice_context = &"tob"
				state = State.CHOICE
				player.set_enabled(false)
				var tob_options: Array[Dictionary] = []
				if has_water or water_offered:
					tob_options.append({"id": &"water", "text": "Água apenas"})
				if veterinary_guidance:
					tob_options.append({"id": &"adult_care", "text": "Cuidado com adulto"})
				if adult_accompanies:
					tob_options.append({"id": &"vet", "text": "Buscar veterinário"})
				if tob_options.is_empty():
					tob_options = [
						{"id": &"water", "text": "Água apenas"},
						{"id": &"adult_care", "text": "Cuidado com adulto"},
						{"id": &"vet", "text": "Buscar veterinário"}
					]
				ui.show_choices("Tob não está bem", "Você percebe que Tob precisa de cuidado. Como vai ajudá-lo?", tob_options)
	_refresh_ui()
 
func _show_adult_choices() -> void:
	_choice_context = &"adult"
	state = State.CHOICE
	player.set_enabled(false)
	ui.show_dialogue_choices("Criança", "Temos que levar o Tob no médico.", [{"id": &"guidance", "text": "Pedir orientação"}, {"id": &"appointment", "text": "Ir ao veterinário"}, {"id": &"cancel", "text": "Explorar"}])
 
func _choose(id: StringName) -> void:
	if state != State.CHOICE:
		return
	if _choice_context == &"adult":
		match id:
			&"guidance":
				veterinary_guidance = true
				_talked_to_mother = true
				_show_street_mother_visual_only()
				_sync_area_interactions(street)
				var guidance_text := content.guidance if content != null and not content.guidance.is_empty() else "A mãe orienta como cuidar de Tob com segurança."
				_dialogue("Mãe", guidance_text)
			&"appointment":
				adult_accompanies = true
				_talked_to_mother = true
				_show_street_mother_visual_only()
				_sync_area_interactions(street)
				var referral_text := content.referral if content != null and not content.referral.is_empty() else "A mãe vai acompanhar você até o veterinário."
				_dialogue("Mãe", referral_text)
			_: _resume()
	else:
		match id:
			&"water":
				if has_water or water_offered:
					has_water = false
					water_offered = true
					if water_bowl != null:
						water_bowl.show()
					_feedback("Só água não é suficiente", content.bad_choice, EMAPhaseUI.Feedback.ERROR)
				else:
					_feedback("Busque água limpa", "Você encontra água na casa. Depois, volte até Tob. Também é importante chamar um adulto.")
			&"adult_care":
				if veterinary_guidance:
					_complete(1, content.adult_result)
				else:
					_feedback("Não dê remédios por conta própria", "Chame a mãe na casa. Antes de qualquer medicamento, o adulto precisa de orientação veterinária.")
			&"vet":
				if adult_accompanies:
					_travel(clinic)
				else:
					_feedback("Precisamos de ajuda adulta", "Entre na casa e convide a mãe para levar Tob ao veterinário.")
			_: _resume()
	_refresh_ui()
 
func _make_visual_only(node: EMAInteractable) -> void:
	if node == null:
		return
	node.set_available(false, false)
	node.modulate = Color.WHITE
	node.title = ""
	var indicator := node.get_node_or_null("%Indicator") as CanvasItem
	if indicator != null:
		indicator.hide()
 
func _show_street_mother_visual_only() -> void:
	street_mother.show()
	_make_visual_only(street_mother)
	street_mother.set_character(&"mother", &"idle")
 
func _is_blocked_target(target: EMAInteractable) -> bool:
	if target == null:
		return false
	if target == street_mother:
		return true
	if _active_area == street and _talked_to_mother:
		if target.action_id == &"door":
			return true
		if target.action_id == &"tob" and adult_accompanies:
			return true
	if _active_area == clinic:
		if target.action_id == &"exit_clinic":
			return true
		if target.action_id == &"adult":
			var is_vet := "veterin" in target.title.to_lower() or "vet" in target.name.to_lower()
			return not is_vet
	return false
 
func _sync_area_interactions(area: EMAEnvironment) -> void:
	if area == null:
		return
	for child in area.find_children("*", "EMAInteractable", true, false):
		var interactable := child as EMAInteractable
		if interactable == null:
			continue
		if area == street and _talked_to_mother and (interactable.action_id == &"door" or (interactable.action_id == &"tob" and adult_accompanies)):
			_make_visual_only(interactable)
		elif area == clinic and interactable.action_id == &"exit_clinic":
			_make_visual_only(interactable)
		elif interactable.action_id == &"vet":
			interactable.set_character(&"doc", &"idle")
		elif interactable.action_id == &"adult":
			var is_vet := "veterin" in interactable.title.to_lower() or "vet" in interactable.name.to_lower()
			if is_vet:
				interactable.set_character(&"doc", &"idle")
			elif area == clinic:
				_make_visual_only(interactable)
				interactable.set_character(&"mother", &"idle")
			else:
				interactable.set_character(&"mother", &"idle")
 
func _feedback(title: String, message: String, tone: EMAPhaseUI.Feedback = EMAPhaseUI.Feedback.NEUTRAL) -> void:
	state = State.FEEDBACK
	player.set_enabled(false)
	ui.show_message(title, message, "Continuar", tone)
 
func _dialogue(speaker: String, message: String) -> void:
	state = State.FEEDBACK
	player.set_enabled(false)
	ui.show_dialogue(speaker, message, "Continuar")
 
func _complete(points: int, message: String) -> void:
	if state == State.COMPLETE:
		return
	affection = points
	state = State.COMPLETE
	player.set_enabled(false)
	_set_tob_animation(&"idle")
	affection_changed.emit(starting_affection + affection)
	phase_completed.emit(affection)
	_refresh_ui()
	ui.show_message("Fase concluída! +%d coração%s" % [points, "s" if points == 2 else ""], message, completion_button_text, EMAPhaseUI.Feedback.SUCCESS)
 
func _advance() -> void:
	if state == State.FEEDBACK:
		_resume()
	elif state == State.COMPLETE:
		if continue_on_complete:
			next_phase_requested.emit()
		else:
			_restart()
 
func _refresh_ui() -> void:
	if _active_area == null:
		return
	var details := "CUIDADO\nÁgua: %s" % ("levando" if has_water else "oferecida" if water_offered else "não")
	if adult_accompanies:
		details += "\nAdulto vai à clínica."
	elif veterinary_guidance:
		details += "\nAdulto orientado."
	else:
		details += "\nChame um adulto."
	ui.update_overview(_active_area.display_name, starting_affection + affection, details, 8 if starting_affection > 0 else 2)
 
func _set_tob_animation(anim_name: StringName) -> void:
	for tob_node in [street_tob, clinic_tob]:
		if tob_node == null:
			continue
		if tob_node is CanvasItem:
			(tob_node as CanvasItem).modulate = Color.WHITE
		var follow_comp := tob_node.get_node_or_null("%Follow") as EMAFollowComponent
		if follow_comp != null:
			follow_comp.following = false
		var spr: AnimatedSprite2D = null
		if tob_node is AnimatedSprite2D:
			spr = tob_node as AnimatedSprite2D
		else:
			spr = tob_node.get_node_or_null("%Visual") as AnimatedSprite2D
		if spr != null:
			spr.modulate = Color.WHITE
			if spr.sprite_frames != null and spr.sprite_frames.has_animation(anim_name):
				spr.play(anim_name)
 
