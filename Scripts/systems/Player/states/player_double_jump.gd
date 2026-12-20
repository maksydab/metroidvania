class_name PlayerDoubleJump
extends PlayerState

func on_enter() -> void:
	force_anim("double_jump")
	player.velocity.y = stats.double_jump_velocity
	player.double_jump_ready = false
	player.is_sprinting = false

func physics_update(delta: float) -> void:
	player.velocity.y = move_toward(player.velocity.y, 0.0, stats.jump_deceleration * delta)
	if player.is_sprinting and stats.can_sprint:
		player.handle_sprint(delta)
	else:
		player.handle_movement()
	_air_jump_transitions()
