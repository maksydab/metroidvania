class_name RunTurnState
extends GroundedState

#region Lifecycle
func enter(player: Player) -> void:
	player.fx.set_wall_slide(false)
	player.fx.set_dash(false)
	player.fx.spawn_dust(0.5)
#endregion

#region Animation
func animation(player: Player) -> Dictionary:
	var duration: float = maxf(player.config.run_turn_seconds, 0.001)
	var t: float = 1.0 - clampf(player.turn_timer / duration, 0.0, 1.0)
	# Skid: top leans toward new direction, then returns to normal; flip at end.
	var skew_amount := sin(clampf(t, 0.0, 1.0) * PI)
	var skew_deg := -skew_amount * 55.0 * float(player.facing)
	var dir: int = player.turn_from_facing
	if t >= 0.95:
		dir = player.facing
	return PlayerAnimator.pose(1.0, 1.0, 0.0, 0.0, {
		"facing_override": dir,
		"skew_deg": skew_deg,
		"hands_visible": false,
	})
#endregion
