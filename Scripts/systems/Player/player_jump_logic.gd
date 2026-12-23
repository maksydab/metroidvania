class_name PlayerJumpLogic
extends RefCounted

## Handles jump buffering, turn/high-jump chord, wall-kick cancel, and jump-cut.

#region State
var p: Player

#endregion

#region Setup
func setup(player: Player) -> void:
	p = player

#endregion

#region Jump Orchestration
func handle_jump(input: PlayerInputFrame) -> void:
	if p.sm.current_name == &"hallowing_bury_enter" or p.sm.current_name == &"hallowing_buried":
		return
	var facing_before_input: int = p.facing
	_update_facing(input.axis)

	var kick_locked: bool = _is_wall_kick_locked()
	var jump_chord_on_start: int = 0
	var chord_handled: bool = false

	if input.jump_pressed:
		var result := _handle_jump_press(facing_before_input, input.dir_pressed, input.axis, kick_locked)
		jump_chord_on_start = result.chord_on_start
		chord_handled = result.handled
	elif input.dir_pressed != 0 and not kick_locked:
		chord_handled = _handle_direction_press_during_pending_jump(input.dir_pressed, facing_before_input)

	if jump_chord_on_start != 0:
		_start_turn_jump_chord(jump_chord_on_start)
	elif not chord_handled:
		maybe_start_turn(input.axis, facing_before_input)
		consume_jump_buffer()

	_apply_jump_cut(input, kick_locked)

func _update_facing(input_dir: float) -> void:
	if input_dir != 0.0 and p.wall.lock <= 0.0 and p.sm.current_name != &"turn" and p.sm.current_name != &"run_turn":
		p.facing = 1 if input_dir > 0.0 else -1

func _is_wall_kick_locked() -> bool:
	# Feature is usually disabled; this only matters while the wall_kick state is active.
	return p.sm.current_name == &"wall_kick" and not (p.wall.kick_phase == 0 and p.wall.kick_windup_timer > 0.0)

func _handle_jump_press(facing_before_input: int, dir_pressed: int, input_axis: float, kick_locked: bool) -> Dictionary:
	var wall_kick_result := _try_handle_wall_kick_jump_press(kick_locked)
	if wall_kick_result.handled:
		return wall_kick_result

	p.jump.buffer = p.config.buffer_seconds
	var held_dir := 0
	if absf(input_axis) > 0.1:
		held_dir = 1 if input_axis > 0.0 else -1
	var vel_dir := 0
	if absf(p.velocity.x) > 30.0:
		vel_dir = 1 if p.velocity.x > 0.0 else -1
	var chord_on_start := 0
	if p.jump.pending_dir != 0 and p.jump.pending_dir_timer > 0.0 and p.jump.pending_dir != p.jump.pending_dir_base_facing:
		chord_on_start = p.jump.pending_dir
	elif dir_pressed != 0 and dir_pressed != facing_before_input:
		chord_on_start = dir_pressed
	elif held_dir != 0 and held_dir != facing_before_input:
		chord_on_start = held_dir
	elif (p.is_on_floor() or p.jump.coyote > 0.0) and held_dir != 0 and vel_dir != 0 and held_dir != vel_dir:
		chord_on_start = held_dir
	p.jump.pending_dir = 0
	p.jump.pending_dir_timer = 0.0
	return {"handled": false, "chord_on_start": chord_on_start}

func _try_handle_wall_kick_jump_press(kick_locked: bool) -> Dictionary:
	if kick_locked:
		# Kick already launched: ignore jump press so the kick completes.
		p.jump.buffer = 0.0
		return {"handled": true, "chord_on_start": 0}
	if p.sm.current_name == &"wall_kick" and p.wall.kick_phase == 0 and p.wall.kick_windup_timer > 0.0:
		_cancel_wall_kick_into_wall_jump()
		return {"handled": true, "chord_on_start": 0}
	return {"handled": false, "chord_on_start": 0}

func _cancel_wall_kick_into_wall_jump() -> void:
	# Windup is the decision window: cancel kick into normal wall jump.
	p.wall.kick_timer = 0.0
	p.wall.kick_windup_timer = 0.0
	p.wall.kick_phase = 2
	p.jump.pending_dir = 0
	p.jump.pending_dir_timer = 0.0
	p.facing = 1 if p.wall.kick_normal > 0.0 else -1
	p.sm.transition_to(&"wall_jump")

func _handle_direction_press_during_pending_jump(dir_pressed: int, facing_before_input: int) -> bool:
	# Don't store wall-away direction as a high-jump chord source.
	var can_promote_air := p.jump.decision_pending and (p.sm.current_name == &"jump" or p.sm.current_name == &"fall")
	if not p.can_turn_jump and not can_promote_air:
		p.jump.pending_dir = 0
		p.jump.pending_dir_timer = 0.0
		return false
	p.jump.pending_dir = dir_pressed
	p.jump.pending_dir_base_facing = facing_before_input
	p.jump.pending_dir_timer = maxf(p.current_jump_decision_window(), 0.12)
	if not (p.jump.decision_pending and dir_pressed != p.jump.decision_base_facing):
		return false

	if not p.can_turn_jump and not can_promote_air:
		p.jump.decision_pending = false
		p.jump.decision_timer = 0.0
		p.jump.buffer = 0.0
		p.jump.cut_pending = false
		return false

	_promote_pending_jump_to_turn_jump(dir_pressed)
	return true

func _promote_pending_jump_to_turn_jump(dir_pressed: int) -> void:
	var can_promote_air := p.jump.decision_pending and (p.sm.current_name == &"jump" or p.sm.current_name == &"fall")
	if not p.can_turn_jump and not can_promote_air:
		p.jump.decision_pending = false
		p.jump.decision_timer = 0.0
		return
	var airborne_promote := not p.is_on_floor() and (p.sm.current_name == &"jump" or p.sm.current_name == &"fall")
	if airborne_promote:
		p.jump.promote_from = p.velocity
		p.jump.promote_start_elapsed = p.jump.elapsed
		p.jump.promote_dir = dir_pressed
		p.jump.promote_blend_time = 0.0
		p.jump.promote_blend_duration = 0.15
		p.jump.promote_active = true
	p.jump.high = true
	p.jump.high_dir = dir_pressed
	p.jump.decision_pending = false
	p.jump.decision_timer = 0.0
	p.jump.cut_pending = false
	p.facing = dir_pressed
	p.turn_from_facing = p.jump.decision_base_facing
	p.jump.turn_jump_timer = p.config.turn_jump_seconds
	p.dash.run_active = false
	p.dash.run_dash_consumed = false
	p.sm.transition_to(&"turn_jump")

func _start_turn_jump_chord(jump_chord_on_start: int) -> void:
	p.jump.high_dir = jump_chord_on_start
	p.facing = jump_chord_on_start
	p.jump.buffer = 0.0
	p.dash.run_active = false
	p.dash.run_dash_consumed = false
	p.jump.pending_dir = 0
	p.jump.pending_dir_timer = 0.0
	if not p.can_turn_jump:
		p.jump.high = false
		if p.is_on_wall() and not p.is_on_floor() and not p.sensor.is_wall_beam_reflect():
			p.sm.transition_to(&"wall_jump")
		else:
			p.sm.transition_to(&"jump")
	else:
		p.sm.transition_to(&"turn_jump")

func _apply_jump_cut(input: PlayerInputFrame, kick_locked: bool) -> void:
	if input.jump_released and p.velocity.y < 0.0:
		if p.jump.decision_pending:
			p.jump.cut_pending = true
		elif not kick_locked:
			p.velocity.y *= p.config.jump_cut

	if p.jump.cut_pending and not p.jump.decision_pending:
		p.velocity.y *= p.config.jump_cut
		p.jump.cut_pending = false

#endregion

#region Turn & Buffer Helpers
func maybe_start_turn(input_dir: float, previous_facing: int) -> void:
	if not p.is_on_floor() or p.wall.lock > 0.0:
		return
	if p.sm.current_name != &"idle" and p.sm.current_name != &"walk" and p.sm.current_name != &"run" and p.sm.current_name != &"dash" and p.sm.current_name != &"turn" and p.sm.current_name != &"run_turn" and p.sm.current_name != &"land":
		return
	if input_dir == 0.0:
		return
	var keep_run := Manager.inputs.is_pressed(p.ACTION_RUN)
	if signf(input_dir) == float(previous_facing):
		return
	p.turn_from_facing = previous_facing
	p.facing = 1 if input_dir > 0.0 else -1
	p.turn_is_run = keep_run and p.dash_unlocked
	p.turn_timer = p.config.run_turn_seconds if p.turn_is_run else p.config.turn_seconds
	if keep_run:
		p.dash.run_active = true
		# Dash restart is handled after turn ends so high-jump window keeps priority.
	else:
		p.dash.run_active = false
		p.dash.run_dash_consumed = false

func consume_jump_buffer() -> void:
	if p.jump.buffer <= 0.0:
		return
	if p.sm.current_name == &"ledge_getup":
		p.jump.buffer = 0.0
		return
	if p.sm.current_name == &"ledge_grab":
		p.sm.transition_to(&"ledge_jump")
		return
	if p.sm.current_name == &"turn" or p.sm.current_name == &"run_turn" or p.turn_timer > 0.0:
		if not p.can_turn_jump:
			# Fall through to normal jump handling below.
			pass
		else:
			p.jump.high_dir = p.facing
			p.sm.transition_to(&"turn_jump")
			return
	if p.is_on_wall() and not p.is_on_floor() and not p.sensor.is_wall_beam_reflect():
		p.sm.transition_to(&"wall_jump")
	elif p.jump.coyote > 0.0:
		p.sm.transition_to(&"jump")
	elif not p.is_on_floor() and p.beam_unlocked and not p.beam_skill.air_once and not p.beam_skill.consumed:
		p.jump.buffer = 0.0
		p.sm.transition_to(&"beam")
#endregion
