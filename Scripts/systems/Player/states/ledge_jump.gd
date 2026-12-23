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
func animation(player: Player) -> String:
	return "ledge_jump"
#endregion
