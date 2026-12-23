class_name LedgeGrabState
extends PlatformerState

#region Lifecycle
func enter(player: Player) -> void:
	player.motor.cancel_jump_decision()
	player.dash.refresh_air_dash()
	player.beam_skill.refresh_air()
	player.velocity = Vector2.ZERO
	player.ledge.grab_timer = 0.0
	player.wall.jump_count = 0
	player.global_position = player.ledge.snap_position
	player.fx.set_wall_slide(false)
	player.fx.set_dash(false)
	player.fx.spawn_dust(0.4)
#endregion

#region Physics
func physics_update(player: Player, delta: float) -> void:
	player.velocity = Vector2.ZERO
	player.global_position = player.ledge.snap_position
	player.ledge.grab_timer += delta
#endregion

#region Animation
func animation(_player: Player) -> String:
	return "ledge_grab"
#endregion
