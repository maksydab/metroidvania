class_name FallState
extends AirborneState

#region Physics
func physics_update(player: Player, delta: float) -> void:
	player.fx.set_dash(false)
	player.fx.set_wall_slide(false)
	super.physics_update(player, delta)
#endregion

#region Animation
func animation(player: Player) -> Dictionary:
	var speed_t := clampf(player.velocity.y / maxf(player.config.max_fall, 1.0), 0.0, 1.0)
	return PlayerAnimator.pose(1.12, 0.90, 0.0, 0.0, {
		"hands_visible": true,
		"hand_l": Vector2(-24.0, -12.0 - speed_t * 4.0),
		"hand_r": Vector2(24.0, -12.0 - speed_t * 4.0),
	})
#endregion
