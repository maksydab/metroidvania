class_name DashState
extends PlatformerState
var old_velocity = 0 
#region Lifecycle
func enter(player: Player) -> void:
	if player.sm.previous_name != &"dash":
		old_velocity=player.velocity.x 
	player.dash.timer = player.config.dash_seconds
	player.dash.boost_timer = player.config.dash_boost_seconds
	player.dash.level_timer = player.config.dash_level_seconds
	if not player.is_on_floor():
		player.dash.air_once = true
		# Don't kill an active upward jump.
		#if player.velocity.y >= 0.0:
		#	player.velocity.y = 0.0
	var dir: float = float(player.facing)
	var input_dir: float = player.input.axis
	if input_dir != 0.0:
		dir = signf(input_dir)
		player.facing = 1 if dir > 0.0 else -1
	if absf(player.velocity.x) < player.config.dash_speed:
		player.velocity.x = dir * player.config.dash_speed
	player.fx.set_wall_slide(false)
	player.fx.set_run(false)
	player.fx.play_dash()
	player.fx.set_dash(true)

func exit(player: Player) -> void:
	player.dash.level_timer = 0.0
	player.fx.set_dash(false)
	player.velocity.x = old_velocity
	old_velocity=0
#endregion

#region Physics
func physics_update(player: Player, delta: float) -> void:
	if player.is_on_floor():
		player.motor.apply_ground_movement(delta)
	else:
		player.motor.apply_air_movement(delta)
		# Dash is horizontal-only; vertical motion keeps normal gravity.
		#player.motor.apply_gravity(delta)
#endregion

#region Animation
func animation(player: Player) -> String:
	return "dash"
#endregion
