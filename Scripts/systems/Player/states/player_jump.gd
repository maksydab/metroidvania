class_name PlayerJump
extends State
#soup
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

var _player: Player
var _input: InputSystem

const BUFFER_TIME := 0.1
var _buffer: float = 0.0

func physics_update(dt: float) -> void:
	if input == null:
		return
	if input.is_just_pressed("confirm"):
		_buffer = BUFFER_TIME
	else:
		_buffer = maxf(_buffer - dt, 0.0)
