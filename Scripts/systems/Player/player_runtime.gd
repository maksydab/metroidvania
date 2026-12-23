class_name PlayerRuntime
extends RefCounted

#region Jump
class Jump:
	var coyote: float = 0.0
	var buffer: float = 0.0
	var decision_timer: float = 0.0
	var decision_pending: bool = false
	var decision_base_facing: int = 1
	var high: bool = false
	var high_dir: int = 0
	var cut_pending: bool = false
	var impulse_active: bool = false
	var pending_dir: int = 0
	var pending_dir_timer: float = 0.0
	var pending_dir_base_facing: int = 1
	var turn_jump_timer: float = 0.0
	var elapsed: float = 0.0
	var start_speed_x: float = 0.0
	var promote_blend_time: float = 0.0
	var promote_blend_duration: float = 0.12
	var promote_from := Vector2.ZERO
	var promote_to := Vector2.ZERO
	var promote_active: bool = false
	var promote_start_elapsed: float = 0.0
	var promote_dir: int = 0

	func tick(delta: float, on_floor: bool, coyote_seconds: float) -> void:
		buffer = maxf(0.0, buffer - delta)
		turn_jump_timer = maxf(0.0, turn_jump_timer - delta)
		decision_timer = maxf(0.0, decision_timer - delta)
		pending_dir_timer = maxf(0.0, pending_dir_timer - delta)
		if pending_dir_timer <= 0.0:
			pending_dir = 0
		if decision_pending and decision_timer <= 0.0:
			decision_pending = false
		coyote = coyote_seconds if on_floor else maxf(0.0, coyote - delta)
		if not on_floor and impulse_active:
			elapsed += delta
		# promote_blend_time advanced in motor.apply_promote_blend()

	func reset_on_land() -> void:
		impulse_active = false
		high = false
		decision_pending = false
		cut_pending = false
		pending_dir = 0
		pending_dir_timer = 0.0
		elapsed = 0.0
		start_speed_x = 0.0
		promote_blend_time = 0.0
		promote_blend_duration = 0.12
		promote_from = Vector2.ZERO
		promote_to = Vector2.ZERO
		promote_active = false
		promote_start_elapsed = 0.0
		promote_dir = 0

#endregion

#region Wall
class Wall:
	var lock: float = 0.0
	var jump_timer: float = 0.0
	var jump_count: int = 0
	var kick_timer: float = 0.0
	var kick_cooldown: float = 0.0
	var kick_used: bool = false
	var kick_phase: int = 0
	var kick_windup_timer: float = 0.0
	var kick_normal: float = 0.0
	var high_jump_window: float = 0.0

	func tick(delta: float) -> void:
		lock = maxf(0.0, lock - delta)
		jump_timer = maxf(0.0, jump_timer - delta)
		kick_timer = maxf(0.0, kick_timer - delta)
		kick_windup_timer = maxf(0.0, kick_windup_timer - delta)
		kick_cooldown = maxf(0.0, kick_cooldown - delta)
		high_jump_window = maxf(0.0, high_jump_window - delta)

	func reset_on_land() -> void:
		kick_used = false
		jump_count = 0
		high_jump_window = 0.0

#endregion

#region Dash
class Dash:
	var timer: float = 0.0
	var boost_timer: float = 0.0
	var level_timer: float = 0.0
	var air_once: bool = false
	var run_dash_consumed: bool = false
	var run_active: bool = false

	func tick(delta: float) -> void:
		timer = maxf(0.0, timer - delta)
		boost_timer = maxf(0.0, boost_timer - delta)
		level_timer = maxf(0.0, level_timer - delta)

	func reset_on_land() -> void:
		air_once = false

	func refresh_air_dash() -> void:
		# Allows dash again after wall/ledge interactions, but requires a fresh press.
		timer = 0.0
		air_once = false
		run_dash_consumed = true

#endregion

#region Beam
class BeamSkill:
	var air_once: bool = false
	var consumed: bool = true
	var pressed: bool = false

	func reset_on_land() -> void:
		air_once = false

	func refresh_air() -> void:
		# Allows beam again after wall/ledge interactions, but requires a fresh press.
		air_once = false
		consumed = true
#endregion

#region Ledge
class Ledge:
	var cooldown: float = 0.0
	var snap_position := Vector2.ZERO
	var wall_dir: int = 0
	var getup_timer: float = 0.0
	var grab_timer: float = 0.0
	var jump_timer: float = 0.0

	func tick(delta: float) -> void:
		cooldown = maxf(0.0, cooldown - delta)
		getup_timer = maxf(0.0, getup_timer - delta)
		jump_timer = maxf(0.0, jump_timer - delta)

#endregion

#region Hallowing
class Hallowing:
	var buried_turning: bool = false
	var buried_timer: float = 0.0
	var bury_enter_timer: float = 0.0
#endregion
