class_name FallState
extends AirborneState

#region Physics
func physics_update(player: Player, delta: float) -> void:
	player.fx.set_dash(false)
	player.fx.set_wall_slide(false)
	super.physics_update(player, delta)
#endregion

#region Animation
func animation(player: Player) -> String:
	return "fall"
#endregion
