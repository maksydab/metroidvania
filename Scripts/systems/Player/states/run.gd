class_name RunState
extends GroundedState

#region Lifecycle
func enter(player: Player) -> void:
	player.fx.set_dash(false)
	player.fx.set_wall_slide(false)
	player.fx.set_run(true)
	player.fx.set_walk(true, true)

func exit(player: Player) -> void:
	player.fx.set_run(false)
	player.fx.set_walk(false)
#endregion

#region Animation
func animation(player: Player) -> Dictionary:
	var t: float = player.anim_clock * 14.0
	var bob: float = absf(sin(t))
	var swing: float = sin(t)
	return PlayerAnimator.pose(1.0 + 0.10 * bob, 1.0 - 0.10 * bob, -5.0 * float(player.facing), 0.0, {
		"hands_visible": true,
		"hand_l": Vector2(-22.0 - swing * 6.0, 1.0 + absf(cos(t)) * 4.0),
		"hand_r": Vector2(22.0 + swing * 6.0, 1.0 + absf(sin(t)) * 4.0),
	})
#endregion
