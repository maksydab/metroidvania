class_name PlayerMotor
extends RefCounted

## Movement and jump physics helpers for the player.

#region State
var p: Player

#endregion

#region Setup
func setup(player: Player) -> void:
	p = player

#endregion

#region Movement
func get_run_speed() -> float:
	if p.dash.boost_timer <= 0.0:
		return p.config.run_speed
	var t: float = clampf(p.dash.boost_timer / p.config.dash_boost_seconds, 0.0, 1.0)
	return lerpf(p.config.run_speed, p.config.dash_speed, t)

func apply_ground_movement(delta: float) -> void:
	var input_dir: float = p.input.axis
	var sprint_held := Manager.inputs.is_pressed(p.ACTION_RUN) and p.dash_unlocked
	var dashing: bool = p.dash.timer > 0.0
	if is_zero_approx(input_dir):
		if sprint_held:
			input_dir = float(p.facing)
		else:
			p.dash.run_active = false
			if dashing:
				p.velocity.x = move_toward(p.velocity.x, 0.0, p.config.friction_ground * delta)
			else:
				p.velocity.x = 0.0
			return
	elif sprint_held:
		p.dash.run_active = true
	var is_running: bool = p.dash.run_active or sprint_held
	if not is_running and not dashing and not is_zero_approx(p.velocity.x):
		if signf(input_dir) != signf(p.velocity.x):
			p.velocity.x = 0.0
	var speed: float = get_run_speed() if is_running else p.config.walk_speed
	var target_speed: float = input_dir * speed
	p.velocity.x = move_toward(p.velocity.x, target_speed, p.config.accel_ground * delta)
func apply_air_movement(delta: float) -> void:
	if p.beam_midpoint_timer > 0.0:
		return
	var input_dir: float = p.input.axis
	var speed: float = get_run_speed() if p.dash.run_active else p.config.walk_speed
	var target_speed: float = input_dir * speed
	if p.wall.lock <= 0.0:
		p.velocity.x = move_toward(p.velocity.x, target_speed, p.config.accel_air * delta)
	else:
		p.velocity.x = move_toward(p.velocity.x, 0.0, 160.0 * delta)

func apply_gravity(delta: float) -> void:
	if not p.is_on_floor():
		var g: float = p.config.gravity * p.config.gravity_multiplier
		p.velocity.y = minf(p.velocity.y + g * delta, p.config.max_fall)
#endregion

#region Jump
func start_jump(is_high: bool, dir: int) -> void:
	if not p.jump.impulse_active:
		p.velocity.y = -p.config.jump_velocity * p.config.jump_velocity_multiplier
		p.jump.impulse_active = true
		p.fx.play_jump()
	p.jump.buffer = 0.0
	p.jump.coyote = 0.0
	p.jump.high = is_high
	p.jump.high_dir = dir if dir != 0 else p.facing
	p.jump.elapsed = 0.0
	p.jump.start_speed_x = p.velocity.x
	p.jump.promote_active = false
	p.jump.promote_blend_time = 0.0
	if is_high:
		p.jump.decision_pending = false
		p.jump.decision_timer = 0.0
		p.jump.cut_pending = false
		p.jump.turn_jump_timer = p.config.turn_jump_seconds
		p.fx.spawn_dust(0.9)
	else:
		p.jump.decision_pending = p.high_jump_unlocked
		p.jump.decision_timer = maxf(p.current_jump_decision_window(), 0.12)
		p.jump.decision_base_facing = p.facing
		p.jump.turn_jump_timer = 0.0
		p.fx.spawn_dust(0.8)
	p.fx.set_wall_slide(false)
	p.fx.set_dash(false)

func cancel_jump_decision() -> void:
	p.jump.decision_pending = false
	p.jump.cut_pending = false
	p.jump.impulse_active = false

func apply_promote_blend(delta: float) -> bool:
	if not p.jump.promote_active:
		return false
	p.jump.promote_blend_time = minf(p.jump.promote_blend_time + delta, p.jump.promote_blend_duration)
	var d := maxf(p.jump.promote_blend_duration, 0.001)
	var alpha := clampf(p.jump.promote_blend_time / d, 0.0, 1.0)
	# Smoothstep for a softer transition.
	alpha = alpha * alpha * (3.0 - 2.0 * alpha)
	var target_elapsed := p.jump.promote_start_elapsed + p.jump.promote_blend_time
	var to_v := simulate_high_jump_velocity_from_start(p.jump.promote_dir, target_elapsed, p.jump.start_speed_x)
	p.velocity = p.jump.promote_from.lerp(to_v, alpha)
	if p.jump.promote_blend_time >= p.jump.promote_blend_duration:
		p.jump.promote_active = false
		p.velocity = to_v
	return true

func simulate_high_jump_velocity_from_start(dir: int, elapsed: float, start_vx: float) -> Vector2:
	var dt := 1.0 / 60.0
	var t := 0.0
	var vx := start_vx
	var vy := -p.config.jump_velocity * p.config.jump_velocity_multiplier
	var target_speed := float(dir) * p.config.turn_jump_h_speed
	var base_gravity: float = p.config.gravity * p.config.gravity_multiplier
	var steps := int(ceil(maxf(elapsed, 0.0) / dt))
	for i in range(steps):
		var step := minf(dt, elapsed - t)
		if step <= 0.0:
			break
		vx = move_toward(vx, target_speed, p.config.turn_jump_accel * step)
		var g := base_gravity
		if vy < 0.0:
			g = base_gravity * p.config.jump_high_gravity_scale
		vy = minf(vy + g * step, p.config.max_fall)
		t += step
	return Vector2(vx, vy)

func apply_jump_air_movement(delta: float) -> void:
	if p.jump.high:
		var target_speed: float = float(p.jump.high_dir) * p.config.turn_jump_h_speed
		p.velocity.x = move_toward(p.velocity.x, target_speed, p.config.turn_jump_accel * delta)
	else:
		apply_air_movement(delta)

func apply_jump_gravity(delta: float) -> void:
	if not p.is_on_floor():
		var g: float = p.config.gravity * p.config.gravity_multiplier
		if p.jump.high and p.velocity.y < 0.0:
			g *= p.config.jump_high_gravity_scale
		p.velocity.y = minf(p.velocity.y + g * delta, p.config.max_fall)
		_cap_high_jump_ceiling()
func _cap_high_jump_ceiling() -> void:
	var should_cap := (p.jump.high or p.beam_midpoint_timer > 0.0) and p.velocity.y < 0.0
	if not should_cap:
		return
	if p.sensors_node == null or not p.sensors_node.has_method("get_ceiling_distance"):
		return
	var distance := float(p.sensors_node.call("get_ceiling_distance"))
	if distance == INF:
		return
	var threshold := maxf(0.0, p.config.high_jump_ceiling_stop_distance)
	if threshold <= 0.0 or distance >= threshold:
		return
	var t := clampf(distance / threshold, 0.0, 1.0)
	# Ease to zero as ceiling approaches; never invert direction.
	p.velocity.y = -absf(p.velocity.y) * t

#endregion

#region Animation
func jump_animation() -> Dictionary:
	if p.jump.high:
		var t: float = 1.0 - clampf(p.jump.turn_jump_timer / p.config.turn_jump_seconds, 0.0, 1.0)
		return PlayerAnimator.pose(lerpf(0.78, 1.0, t), lerpf(1.18, 1.0, t), 360.0 * t * float(p.facing), 0.0, {
			"hands_visible": true,
			"hand_l": Vector2(-24.0, -10.0 + sin(t * TAU) * 3.0),
			"hand_r": Vector2(24.0, -10.0 - sin(t * TAU) * 3.0),
		})
	if p.jump.decision_pending:
		# High-jump action window feedback: clear flip + squash/stretch.
		var w := maxf(p.current_jump_decision_window(), 0.001)
		var t: float = 1.0 - clampf(p.jump.decision_timer / w, 0.0, 1.0)
		var pulse: float = sin(clampf(t, 0.0, 1.0) * PI)
		return PlayerAnimator.pose(0.68, 1.38, 0.0, -3.0 * pulse, {
			"facing_override": -p.facing,
			"hands_visible": true,
			"hand_l": Vector2(-16.0, -12.0),
			"hand_r": Vector2(16.0, -12.0),
		})
	var rising: bool = p.velocity.y < 0.0
	if rising:
		return PlayerAnimator.pose(0.82, 1.20, 0.0, 0.0, {
			"hands_visible": true,
			"hand_l": Vector2(-20.0, -10.0),
			"hand_r": Vector2(20.0, -10.0),
		})
	return PlayerAnimator.pose(0.88, 1.12, 0.0, 0.0, {
		"hands_visible": true,
		"hand_l": Vector2(-22.0, -2.0),
		"hand_r": Vector2(22.0, -2.0),
	})
#endregion
