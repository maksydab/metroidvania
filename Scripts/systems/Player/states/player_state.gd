class_name PlayerState
extends State

var player: Player:
	get:
		if _player == null:
			_player = this_node as Player
		return _player

var stats: PlayerStats:
	get:
		if _stats == null and player != null:
			_stats = player.stats
		return _stats

var input: InputSystem:
	get:
		if _input == null and player != null:
			_input = player.input_system
		return _input

var _player: Player
var _stats: PlayerStats
var _input: InputSystem

func force_anim(anim_name: String) -> void:
	if player == null:
		return
	var ap := player.animation_player
	if ap == null or not ap.has_animation(anim_name):
		return
	ap.stop()
	ap.play(anim_name)
	ap.seek(0.0, true)

func ensure_anim(anim_name: String) -> void:
	if player == null:
		return
	var ap := player.animation_player
	if ap == null or not ap.has_animation(anim_name):
		return
	if ap.current_animation != anim_name or not ap.is_playing():
		ap.play(anim_name)

func prev_state_name() -> String:
	if state_machine and state_machine.current:
		return state_machine.current.name
	return ""

func _air_jump_transitions() -> void:
	if input.is_just_released("jump") or player.velocity.y >= 0.0:
		player.velocity.y = 0.0
		switch_state("Fall")
	elif input.is_just_pressed("jump") and player.double_jump_ready and stats.can_dubble_jump:
		switch_state("DoubleJump")
	elif input.is_just_pressed("sprint") and player.dash_ready and stats.can_dash and player.dash_cooldwon_time_left <= 0.0:
		switch_state("Dash")

func _try_air_dash() -> bool:
	if input.is_just_pressed("sprint") and player.dash_ready and stats.can_dash and player.dash_cooldwon_time_left <= 0.0:
		switch_state("Dash")
		return true
	return false
