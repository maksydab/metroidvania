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
func animation(player: Player) -> Dictionary:
	var total: float = maxf(player.config.hallowing_bury_enter_seconds, 0.001)
	var t: float = clampf(1.0 - (player.hallowing.bury_enter_timer / total), 0.0, 1.0)
	var flatten_t: float = clampf(t / maxf(player.config.hallowing_bury_flatten_seconds / total, 0.001), 0.0, 1.0)
	var flatten_ease: float = 1.0 - pow(1.0 - flatten_t, 3.0)
	var sx: float = lerpf(1.0, 1.8, flatten_ease)
	var sy: float = lerpf(1.0, 0.12, flatten_ease)
	var y_offset: float = 0.0
	if t > 0.2 and t < 0.95:
		y_offset = -sin((t - 0.2) / 0.75 * PI) * 64.0
	return PlayerAnimator.pose(sx, sy, 0.0, y_offset, {
		"hands_visible": true,
		"hand_l": Vector2(-18.0, 6.0 - y_offset * 0.1),
		"hand_r": Vector2(18.0, 6.0 - y_offset * 0.1),
	})
#endregion
