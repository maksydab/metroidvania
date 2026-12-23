class_name WalkState
extends GroundedState

#region Lifecycle
func enter(player: Player) -> void:
	player.fx.set_dash(false)
	player.fx.set_wall_slide(false)
	player.fx.set_walk(true, false)

func exit(player: Player) -> void:
	player.fx.set_walk(false)
#endregion

#region Animation
func animation(player: Player) -> String:
	return "walk"
#endregion
