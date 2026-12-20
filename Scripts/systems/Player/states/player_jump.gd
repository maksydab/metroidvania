class_name PlayerJump
extends PlayerState

func on_enter() -> void:
	var prev := prev_state_name()
	if prev != "Turning":
		force_anim("jump")
	if prev != "WallJump":
		player.velocity.y = stats.jump_velocity
	player.stop_coyote()

func physics_update(delta: float) -> void:
	player.velocity.y = move_toward(player.velocity.y, 0.0, stats.jump_deceleration * delta)
	if player.is_sprinting and stats.can_sprint:
		player.handle_sprint(delta)
	else:
		player.handle_movement()
	_air_jump_transitions()
