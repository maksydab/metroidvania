class_name IdleState
extends GroundedState

#region Lifecycle
func enter(player: Player) -> void:
	player.fx.set_dash(false)
	player.fx.set_wall_slide(false)
#endregion

#region Animation
func animation(player: Player) -> Dictionary:
	var breathe: float = sin(player.anim_clock * 2.4)
	var bob: float = sin(player.anim_clock * 2.4)
	return PlayerAnimator.pose(1.0 + 0.04 * breathe, 1.0 - 0.04 * breathe, 0.0, 0.0, {
		"hands_visible": true,
		"hand_l": Vector2(-22.0, 2.0 + bob * 1.5),
		"hand_r": Vector2(22.0, 2.0 - bob * 1.5),
	})
#endregion
