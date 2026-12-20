class_name PlayerFloat
extends PlayerState

func on_enter() -> void:
	force_anim("float")
	player.velocity.y = 0.0
	player.is_sprinting = false

func physics_update(delta: float) -> void:
	player.velocity.y = move_toward(player.velocity.y, stats.float_velocity, stats.float_gravity * delta)
	player.handle_movement(0.0, stats.walk_velocity, stats.float_acceleration * delta)
	if player.is_on_floor():
		switch_state("Floor")
	elif input.is_just_released("jump"):
		player.start_float_cooldown()
		switch_state("Fall")
	elif stats.can_ledge_climb and player.is_input_toward_facing() and player.is_ledge() and player.is_space():
		switch_state("LedgeClimb")
	elif player.is_input_toward_facing() and player.can_wall_slide():
		switch_state("WallSlide")
	else:
		_try_air_dash()
