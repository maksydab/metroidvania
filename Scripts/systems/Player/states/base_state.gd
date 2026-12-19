class_name BaseState
extends State

var player: Player:
	get:
		if _player == null:
			_player = this_node as Player
		return _player

var input: InputSystem:
	get:
		if _input == null and player != null:
			_input = player.input_system
		return _input

var stats: PlayerStats:
	get:
		if _stats == null and player != null:
			_stats = player.stats
		return _stats

var _player: Player
var _input: InputSystem
var _stats: PlayerStats


func physics_update(dt: float) -> void:
	_handle_horizontal()
	_handle_gravity(dt)
	_handle_jump()


func _handle_horizontal() -> void:
	if input == null or stats == null:
		return
	var axis := input.get_axis("move_left", "move_right")
	var multiplier := 1.0 if player.is_on_floor() else stats.air_control
	player.velocity.x = axis * stats.speed * multiplier


func _handle_gravity(dt: float) -> void:
	if stats == null:
		return
	if not player.is_on_floor():
		player.velocity.y = minf(
			player.velocity.y + stats.gravity * dt,
			stats.max_fall_speed
		)


func _handle_jump() -> void:
	if input == null or stats == null:
		return
	if input.is_just_pressed("jump") and player.is_on_floor():
		player.velocity.y = stats.jump_velocity
