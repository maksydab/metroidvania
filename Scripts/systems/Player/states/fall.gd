class_name FallState
extends AirborneState

#region Lifecycle
func enter(player: Player) -> void:
	super.enter(player)
	if player.sm.previous_name == &"jump":
		player.jump_trans_timer = player.config.jump_trans_seconds
#endregion

#region Physics
func physics_update(player: Player, delta: float) -> void:
	player.fx.set_dash(false)
	player.fx.set_wall_slide(false)

	super.physics_update(player, delta)
#endregion

#region Animation
func animation(player: Player) -> String:
	if player.jump_trans_timer > 0.0:
		return "jump_trans"
	return "fall"
#endregion
