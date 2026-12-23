class_name WallSlideState
extends AirborneState

#region Lifecycle
func enter(player: Player) -> void:
	player.motor.cancel_jump_decision()
	player.wall.lock = 0.0
	player.wall.high_jump_window = player.config.wall_slide_high_jump_window_seconds
	player.dash.refresh_air_dash()
	player.beam_skill.refresh_air()
	player.fx.set_dash(false)
	player.fx.set_wall_slide(true, player.sensor.wall_normal_x())

func exit(player: Player) -> void:
	player.wall.high_jump_window = 0.0
	player.fx.set_wall_slide(false)
#endregion

#region Physics
func physics_update(player: Player, delta: float) -> void:
	player.fx.set_wall_slide(true, player.sensor.wall_normal_x())
	super.physics_update(player, delta)
#endregion

#region Animation
func animation(player: Player) -> String:
	return "wall_slide"
#endregion
