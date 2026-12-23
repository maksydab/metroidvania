class_name LandState
extends GroundedState

#region Lifecycle
func enter(player: Player) -> void:
	player.land_timer = player.config.land_seconds
	player.fx.set_wall_slide(false)
	player.fx.set_dash(false)
	player.fx.play_land()
	player.fx.spawn_dust(1.0)
#endregion

#region Animation
func animation(player: Player) -> Dictionary:
	var t: float = clampf(player.land_timer / player.config.land_seconds, 0.0, 1.0)
	return PlayerAnimator.pose(1.0 + 0.18 * t, 1.0 - 0.16 * t, 0.0, 0.0, {
		"hands_visible": true,
		"hand_l": Vector2(-22.0, 4.0 + t * 4.0),
		"hand_r": Vector2(22.0, 4.0 + t * 4.0),
	})
#endregion
