class_name LedgeGetupState
extends PlatformerState

#region Lifecycle
func enter(player: Player) -> void:
	player.ledge.getup_timer = player.config.ledge_getup_seconds
	player.velocity = Vector2.ZERO
	player.global_position = player.ledge.snap_position
	player.dash.refresh_air_dash()
	player.beam_skill.refresh_air()
	player.fx.set_dash(false)
	player.fx.set_wall_slide(false)
#endregion

#region Physics
func physics_update(player: Player, _delta: float) -> void:
	var duration: float = maxf(player.config.ledge_getup_seconds, 0.001)
	var t: float = 1.0 - clampf(player.ledge.getup_timer / duration, 0.0, 1.0)
	var start: Vector2 = player.ledge.snap_position
	var finish := Vector2(start.x + float(player.ledge.wall_dir) * 18.0, start.y - 34.0)
	if not player.can_stand_at(finish):
		player.velocity = Vector2.ZERO
		player.global_position = start
		player.sm.transition_to(&"ledge_grab")
		return
	player.velocity = Vector2.ZERO
	player.global_position = start.lerp(finish, t)
#endregion

#region Animation
func animation(player: Player) -> Dictionary:
	var duration: float = maxf(player.config.ledge_getup_seconds, 0.001)
	var t: float = 1.0 - clampf(player.ledge.getup_timer / duration, 0.0, 1.0)
	var spin: float = sin(t * PI)
	var sx: float = lerpf(0.30, 1.0, t)
	return PlayerAnimator.pose(sx, lerpf(1.15, 1.0, t), 360.0 * t * float(player.facing), 0.0, {
		"sx_override": maxf(0.05, sx * (1.0 - 0.85 * spin)),
		"hands_visible": true,
		"hand_l": Vector2(-20.0, -6.0),
		"hand_r": Vector2(20.0, -6.0),
	})
#endregion
