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
func animation(player: Player) -> String:
	return "landing"
#endregion
