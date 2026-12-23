class_name RunTurnState
extends GroundedState

#region Lifecycle
func enter(player: Player) -> void:
	player.fx.set_wall_slide(false)
	player.fx.set_dash(false)
	player.fx.spawn_dust(0.5)
#endregion

#region Animation
func animation(player: Player) -> String:
	return "run_turn"
#endregion
