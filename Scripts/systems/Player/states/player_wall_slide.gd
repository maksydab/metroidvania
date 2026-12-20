class_name PlayerWallSlide
extends PlayerState

func on_enter() -> void:
	force_anim("wall_slide")
	player.velocity.y = 0.0
	player.double_jump_ready = true
	player.dash_ready = true
	player.is_sprinting = false

func physics_update(delta: float) -> void:
	player.velocity.y = move_toward(player.velocity.y, stats.wall_slide_velocity, stats.wall_slide_gravity * delta)
	player.handle_movement()
	if player.is_on_floor():
		switch_state("Floor")
	elif stats.can_ledge_climb and player.is_ledge() and player.is_space():
		switch_state("LedgeClimb")
	elif not player.can_wall_slide():
		switch_state("Fall")
	elif input.is_just_pressed("jump"):
		switch_state("WallJump")
	elif input.is_just_pressed("sprint") and player.dash_cooldwon_time_left <= 0.0:
		if player.is_input_toward_facing() and stats.can_wall_climb:
			switch_state("WallClimb")
		elif stats.can_dash:
			player.set_facing_direction(-player.facing_direction)
			switch_state("Dash")
