class_name WallJumpState
extends AirborneState

#region Lifecycle
func enter(player: Player) -> void:
	player.motor.cancel_jump_decision()
	player.wall.jump_count += 1
	var is_high_jump := player.jump.high
	player.jump.high = false
	player.jump.turn_jump_timer = 0.0
	var normal_x: float = player.sensor.wall_normal_x()
	player.velocity.x = normal_x * player.config.wall_jump_h
	var jump_v := player.config.wall_jump_v
	if is_high_jump:
		jump_v *= 0.5
	player.velocity.y = -jump_v
	player.facing = 1 if normal_x > 0.0 else -1
	player.wall.lock = player.config.wall_lock_seconds
	player.wall.jump_timer = player.config.wall_lock_seconds
	player.jump.buffer = 0.0
	player.jump.coyote = 0.0
	player.dash.refresh_air_dash()
	player.beam_skill.refresh_air()
	player.fx.set_wall_slide(false)
	player.fx.set_dash(false)
	player.fx.play_jump()
	player.fx.spawn_dust(0.9)
#endregion

#region Animation
func animation(player: Player) -> String:
	return "wall_jump"
#endregion
