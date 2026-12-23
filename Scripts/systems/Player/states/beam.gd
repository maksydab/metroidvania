class_name BeamState
extends PlatformerState

## Beam skill: fast 45-degree dash that bounces off surfaces.

#region Lifecycle
func enter(player: Player) -> void:
	player.beam_timer = player.config.beam_initial_duration_seconds
	player.visual.modulate = Color(3.0, 3.0, 3.0, 1.0)
	player.beam_skill.air_once = true
	player.beam_skill.consumed = true
	player.beam_prediction_pending = false
	player.beam_predicted_next_wall_bounce = false
	player.beam_convert_wall_jump = false
	player.beam_bounce_count = 0
	player.beam_wall_xs.clear()
	player.beam_midpoint_timer = 0.0
	player.motor.cancel_jump_decision()
	player.jump.high = false
	player.jump.turn_jump_timer = 0.0
	player.fx.set_dash(false)
	player.fx.set_run(false)
	player.fx.set_walk(false)
	player.fx.set_wall_slide(false)
	player.floor_snap_length = 0.0
	var angle := deg_to_rad(player.config.beam_angle_degrees)
	var dir := Vector2(cos(angle) * float(player.facing), -sin(angle)).normalized()
	player.velocity = dir * player.config.beam_speed
	print("[beam] enter facing=", player.facing, " vel=", player.velocity, " pos=", player.global_position)

func exit(player: Player) -> void:
	player.visual.modulate = Color(1.0, 1.0, 1.0, 1.0)
	print("[beam] exit vel=", player.velocity, " pos=", player.global_position)
	# Lose speed quickly but gradually after beam ends (unless converted to wall jump).
	if not player.beam_convert_wall_jump:
		player.velocity *= 0.35
		player.velocity.y = 0.0
	player.beam_convert_wall_jump = false
	player.floor_snap_length = 0.0
#endregion

#region Physics
func physics_update(player: Player, delta: float) -> void:
	player.beam_timer -= delta
	player.floor_snap_length = 0.0
	if player.beam_timer <= 0.0:
		if player.is_on_floor():
			player.sm.transition_to(&"idle")
		else:
			player.sm.transition_to(&"fall")
#endregion

#region Animation
func animation(player: Player) -> Dictionary:
	var dir := player.velocity.normalized() if player.velocity.length() > 0.001 else Vector2(float(player.facing), -1.0).normalized()
	var angle := rad_to_deg(dir.angle())
	# Simple stretch in movement direction.
	return PlayerAnimator.pose(1.35, 0.55, angle, 0.0, {
		"hands_visible": true,
		"hand_l": Vector2(-10.0, 0.0),
		"hand_r": Vector2(24.0, 0.0),
		"facing_override": 1,
	})
#endregion
