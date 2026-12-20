class_name PlayerWallJump
extends PlayerState

func on_enter() -> void:
	force_anim("jump")
	player.velocity.y = stats.wall_jump_velocity
	player.set_facing_direction(-player.facing_direction)
	player.saved_position = player.position

func physics_update(delta: float) -> void:
	player.velocity.y = move_toward(player.velocity.y, 0.0, stats.jump_deceleration * delta)
	var distance := absf(player.position.x - player.saved_position.x)
	if distance >= stats.wall_jump_length or player.can_wall_slide():
		switch_state("Jump")
		return
	if player.is_sprinting and stats.can_sprint:
		player.handle_sprint(delta)
	else:
		player.handle_movement(player.facing_direction)
	_air_jump_transitions()
