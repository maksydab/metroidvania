class_name PlayerDash
extends PlayerState

func on_enter() -> void:
	var prev := prev_state_name()
	player.dash_ready = (prev == "Floor" or prev == "WallSlide")
	force_anim("dash")
	player.velocity.y = 0.0
	player.set_facing_direction(signf(input.get_axis("move_left", "move_right")))
	player.velocity.x = player.facing_direction * stats.dash_velocity
	player.saved_position = player.position
	player.dash_jump_buffer = false

func physics_update(delta: float) -> void:
	player.velocity.y = move_toward(player.velocity.y, stats.fall_velocity, stats.fall_gravity * delta)
	player.is_sprinting = input.is_pressed("sprint") and stats.can_sprint
	player.start_dash_cooldown()
	if player.is_on_floor():
		player.start_coyote()
	if input.is_just_pressed("jump"):
		player.dash_jump_buffer = true
	var distance := absf(player.position.x - player.saved_position.x)
	if distance >= stats.dash_length or signf(player.get_last_motion().x) != player.facing_direction:
		if player.dash_jump_buffer and player.coyote_time_left > 0.0:
			switch_state("Jump")
		elif player.is_on_floor():
			switch_state("Floor")
		else:
			switch_state("Fall")
	elif stats.can_ledge_climb and player.is_ledge() and player.is_space():
		switch_state("LedgeClimb")
	elif player.can_wall_slide():
		switch_state("WallSlide")
