class_name WallKickState
extends AirborneState

#region Lifecycle
func enter(player: Player) -> void:
	player.motor.cancel_jump_decision()
	var normal_x: float = player.sensor.wall_normal_x()
	if normal_x == 0.0:
		normal_x = -float(player.facing)
	player.wall.kick_normal = normal_x
	player.velocity.x = -normal_x * 20.0
	player.velocity.y = player.config.wall_slide_speed
	player.facing = 1 if normal_x > 0.0 else -1
	player.wall.kick_phase = 0
	player.wall.kick_windup_timer = player.config.wall_kick_windup_seconds
	player.wall.kick_timer = player.config.wall_kick_seconds
	player.wall.kick_cooldown = player.config.wall_kick_cooldown
	player.wall.kick_used = true
	player.dash.run_dash_consumed = true
	player.jump.buffer = 0.0
	player.jump.coyote = 0.0
	player.fx.set_wall_slide(true, player.sensor.wall_normal_x())
	player.fx.set_dash(false)
	player.fx.spawn_dust(0.6)

func exit(player: Player) -> void:
	player.fx.set_wall_slide(false)
#endregion

#region Physics
func physics_update(player: Player, delta: float) -> void:
	if player.wall.kick_phase == 0:
		player.motor.apply_air_movement(delta)
		player.motor.apply_gravity(delta)
		player.sensor.cap_wall_slide()
		player.velocity.y = maxf(player.velocity.y, player.config.wall_slide_speed)
		if player.wall.kick_windup_timer <= 0.0:
			player.wall.kick_phase = 1
			player.velocity.x = -player.wall.kick_normal * player.config.wall_kick_h
			player.velocity.y = -player.config.wall_jump_v
			player.fx.set_wall_slide(false)
			player.fx.spawn_dust(1.0)
		return
	player.velocity.x = -player.wall.kick_normal * player.config.wall_kick_h
	player.motor.apply_gravity(delta)
	player.sensor.cap_wall_slide()
#endregion

#region Animation
func animation(player: Player) -> Dictionary:
	if player.wall.kick_phase == 0:
		return PlayerAnimator.pose(0.82, 1.10, -8.0 * float(player.facing), 0.0, {
			"hands_visible": true,
			"hand_l": Vector2(-14.0, -10.0),
			"hand_r": Vector2(18.0, -2.0),
		})
	var span: float = maxf(player.config.wall_kick_seconds - player.config.wall_kick_windup_seconds, 0.001)
	var t: float = 1.0 - clampf(player.wall.kick_timer / span, 0.0, 1.0)
	return PlayerAnimator.pose(lerpf(0.78, 1.12, t), lerpf(1.32, 0.92, t), 360.0 * t * float(player.facing), 0.0, {
		"hands_visible": true,
		"hand_l": Vector2(-24.0, -6.0),
		"hand_r": Vector2(24.0, -6.0),
	})
#endregion
