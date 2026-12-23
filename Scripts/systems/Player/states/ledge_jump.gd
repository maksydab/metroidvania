class_name LedgeJumpState
extends AirborneState

#region Lifecycle
func enter(player: Player) -> void:
	player.motor.cancel_jump_decision()
	player.velocity = Vector2(0.0, -player.config.jump_velocity)
	player.ledge.cooldown = player.config.ledge_grab_cooldown
	player.ledge.jump_timer = player.config.ledge_jump_seconds
	player.jump.buffer = 0.0
	player.jump.coyote = 0.0
	player.dash.refresh_air_dash()
	player.beam_skill.refresh_air()
	player.fx.set_dash(false)
	player.fx.set_wall_slide(false)
	player.fx.play_jump()
	player.fx.spawn_dust(0.7)
#endregion

#region Animation
func animation(player: Player) -> Dictionary:
	var t: float = 1.0 - clampf(player.ledge.jump_timer / player.config.ledge_jump_seconds, 0.0, 1.0)
	var spin: float = sin(t * PI)
	var sx: float = lerpf(0.35, 1.0, t)
	return PlayerAnimator.pose(sx, lerpf(1.20, 1.0, t), 360.0 * t * float(player.facing), 0.0, {
		"sx_override": maxf(0.05, sx * (1.0 - 0.85 * spin)),
		"hands_visible": true,
		"hand_l": Vector2(-22.0, -10.0),
		"hand_r": Vector2(22.0, -10.0),
	})
#endregion
