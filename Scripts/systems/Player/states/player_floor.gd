class_name PlayerFloor
extends PlayerState

func on_enter() -> void:
	player.double_jump_ready = true
	player.dash_ready = true

func physics_update(delta: float) -> void:
	if player.is_sprinting and stats.can_sprint:
		ensure_anim("sprint")
		player.handle_sprint(delta)
	else:
		if input.get_axis("move_left", "move_right") != 0.0:
			ensure_anim("walk")
		else:
			ensure_anim("idle")
		player.handle_movement()
	if not player.is_on_floor():
		switch_state("Fall")
	elif input.is_just_pressed("jump"):
		switch_state("Jump")
	elif input.is_just_pressed("sprint") and player.dash_ready and stats.can_dash and player.dash_cooldwon_time_left <= 0.0:
		switch_state("Dash")
	elif player.is_sprinting and stats.can_sprint and player.is_input_against_facing():
		switch_state("Turning")
