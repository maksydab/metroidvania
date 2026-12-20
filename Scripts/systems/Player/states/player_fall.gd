class_name PlayerFall
extends PlayerState

func on_enter() -> void:
	var prev := prev_state_name()
	if prev != "DoubleJump":
		force_anim("fall")
	if prev == "Floor":
		player.start_coyote()

func physics_update(delta: float) -> void:
	player.velocity.y = move_toward(player.velocity.y, stats.fall_velocity, stats.fall_gravity * delta)
	if player.is_sprinting and stats.can_sprint:
		player.handle_sprint(delta)
	else:
		player.handle_movement()
	if player.is_on_floor():
		switch_state("Floor")
		return
	if input.is_just_pressed("jump"):
		if player.coyote_time_left > 0.0:
			switch_state("Jump")
			return
		elif player.double_jump_ready and stats.can_dubble_jump:
			switch_state("DoubleJump")
			return
		elif stats.can_float and player.float_cooldown_time_left <= 0.0:
			switch_state("Float")
			return
	if stats.can_ledge_climb and player.is_input_toward_facing() and player.is_ledge() and player.is_space():
		switch_state("LedgeClimb")
		return
	if player.is_input_toward_facing() and player.can_wall_slide():
		switch_state("WallSlide")
		return
	_try_air_dash()
