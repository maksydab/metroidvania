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
func animation(player: Player) -> Dictionary:
	var t: float = player.anim_clock * 10.0
	var bob: float = absf(sin(t))
	var swing: float = sin(t)
	return PlayerAnimator.pose(1.0 + 0.06 * bob, 1.0 - 0.06 * bob, 0.0, 0.0, {
		"hands_visible": true,
		"hand_l": Vector2(-20.0 - swing * 4.0, 2.0 + absf(cos(t)) * 3.0),
		"hand_r": Vector2(20.0 + swing * 4.0, 2.0 + absf(sin(t)) * 3.0),
	})
#endregion
