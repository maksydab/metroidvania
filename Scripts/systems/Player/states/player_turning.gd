class_name PlayerTurning
extends PlayerState

func on_enter() -> void:
	player.set_facing_direction(-player.facing_direction)

func physics_update(delta: float) -> void:
	if signf(player.velocity.x) == player.facing_direction and player.is_input_against_facing():
		player.set_facing_direction(-player.facing_direction)
	player.handle_sprint(delta)
	if not player.is_on_floor():
		switch_state("Fall")
	elif not player.is_sprinting or player.velocity.x * player.facing_direction >= stats.sprint_velocity:
		switch_state("Floor")
	elif input.is_just_pressed("jump"):
		force_anim("double_jump")
		player.is_sprinting = false
		switch_state("Jump")
