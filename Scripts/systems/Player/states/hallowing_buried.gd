class_name HallowingBuriedState
extends GroundedState

#region Lifecycle
func enter(player: Player) -> void:
	player.velocity = Vector2.ZERO
	player.hallowing.buried_turning = false
	player.hallowing.buried_timer = player.config.hallowing_buried_max_seconds
	player.dash.run_active = false
	player.fx.set_dash(false)
	player.fx.set_wall_slide(false)
	player.fx.set_hallowing(true)
	player.set_hallowing_collision(true)
	player.animator.set_sprite_visible(false)

func exit(player: Player) -> void:
	player.hallowing.buried_turning = false
	player.fx.set_hallowing(false)
	player.set_hallowing_collision(false)
	player.animator.set_sprite_visible(true)
#endregion

#region Physics
func physics_update(player: Player, delta: float) -> void:
	player.velocity.y = minf(player.velocity.y + player.config.gravity * delta, player.config.max_fall)
	var input_dir: float = player.input.axis
	if input_dir != 0.0:
		player.facing = 1 if input_dir > 0.0 else -1
	player.velocity.x = move_toward(
		player.velocity.x,
		float(player.facing) * player.config.hallowing_buried_speed,
		player.config.hallowing_buried_turn_accel * delta
	)
	player.hallowing.buried_turning = signf(player.velocity.x) != 0.0 and signf(player.velocity.x) != float(player.facing)

	player.hallowing.buried_timer = maxf(0.0, player.hallowing.buried_timer - delta)
	var is_locked: bool = player.hallowing.buried_timer > (player.config.hallowing_buried_max_seconds - player.config.hallowing_buried_lock_seconds)
	if player.hallowing.buried_timer <= 0.0:
		if player.can_stand_up():
			player.velocity.x = 0.0
			player.velocity.y = -player.config.jump_velocity
			player.fx.play_jump()
			player.sm.transition_to(&"jump")
		else:
			# Keep buried until there is room to stand.
			player.hallowing.buried_timer = 0.0
		return

	var released: bool = not Input.is_action_pressed(player.ACTION_BEAM)
	if released and not is_locked:
		if player.can_stand_up():
			player.velocity.x = 0.0
			player.motor.start_jump(true, player.facing)
			player.turn_from_facing = -player.facing
			player.sm.transition_to(&"turn_jump")
		else:
			# Can't exit while ceiling blocks normal hitbox.
			player.hallowing.buried_timer = 0.0
		return
#endregion

#region Animation
func animation(_player: Player) -> Dictionary:
	return PlayerAnimator.pose(1.8, 0.12, 0.0, 0.0, {
		"hands_visible": true,
		"hand_l": Vector2(-26.0, 10.0),
		"hand_r": Vector2(26.0, 10.0),
	})
#endregion
