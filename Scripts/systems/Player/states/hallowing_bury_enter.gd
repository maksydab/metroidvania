class_name HallowingBuryEnterState
extends PlatformerState

#region Lifecycle
func enter(player: Player) -> void:
	player.hallowing.bury_enter_timer = player.config.hallowing_bury_enter_seconds
	player.velocity.x = 0.0
	player.dash.run_active = false
	player.fx.set_dash(false)
	player.fx.set_wall_slide(false)
	player.fx.set_hallowing(true)
	player.set_hallowing_collision(true)

func exit(player: Player) -> void:
	# Keep flat shape when transitioning to buried; buried will manage it.
	if player.sm.current_name != &"hallowing_buried":
		player.fx.set_hallowing(false)
		player.set_hallowing_collision(false)
#endregion

#region Physics
func physics_update(player: Player, delta: float) -> void:
	player.velocity.x = 0.0
	player.velocity.y = minf(player.velocity.y + player.config.gravity * delta, player.config.max_fall)
	player.hallowing.bury_enter_timer = maxf(0.0, player.hallowing.bury_enter_timer - delta)
	if player.hallowing.bury_enter_timer <= 0.0 and player.is_on_floor():
		player.sm.transition_to(&"hallowing_buried")
#endregion

#region Animation
func animation(_player: Player) -> String:
	return "hallowing_bury_enter"
#endregion
