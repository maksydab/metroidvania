class_name IdleState
extends GroundedState

#region Lifecycle
func enter(player: Player) -> void:
	player.fx.set_dash(false)
	player.fx.set_wall_slide(false)
#endregion

#region Animation
func animation(player: Player) -> String:
	return "idle"
#endregion
