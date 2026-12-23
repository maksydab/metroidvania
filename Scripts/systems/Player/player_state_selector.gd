class_name PlayerStateSelector
extends RefCounted

## Resolves which state the player should be in.

#region Public API
func update(p: Player) -> void:
	if _try_forced_states(p):
		return
	if not p.is_on_floor():
		_update_airborne(p)
	else:
		_update_grounded(p)

#endregion

#region Forced States
func _try_forced_states(p: Player) -> bool:
	if p.sm.current_name == &"beam":
		p.sm.transition_to(&"beam")
		return true
	if p.wall.jump_timer > 0.0:
		p.sm.transition_to(&"wall_jump")
		return true
	if p.wall.kick_timer > 0.0:
		p.sm.transition_to(&"wall_kick")
		return true
	if p.ledge.jump_timer > 0.0 and not p.is_on_floor():
		p.sm.transition_to(&"ledge_jump")
		return true
	if p.jump.turn_jump_timer > 0.0 and not p.is_on_floor():
		# Last action wins: a fresh dash press during high jump interrupts it.
		# Holding dash from before does NOT interrupt.
		if Manager.inputs.is_just_pressed(p.ACTION_RUN) and p.dash_unlocked and not p.dash.air_once:
			p.jump.turn_jump_timer = 0.0
			p.jump.high = false
			p.dash.run_active = true
			p.dash.run_dash_consumed = true
			p.dash.air_once = true
			p.sm.transition_to(&"dash")
			return true
		p.sm.transition_to(&"turn_jump")
		return true
	return false

#endregion

#region Airborne
func _update_airborne(p: Player) -> void:
	if p.sm.current_name == &"hallowing_buried":
		p.sm.transition_to(&"jump")
		return
	if p.sm.current_name == &"ledge_getup":
		_update_ledge_getup_airborne(p)
		return
	if p.sm.current_name == &"ledge_grab":
		_update_ledge_grab(p)
		return
	if p.sensor.can_grab_ledge():
		p.sm.transition_to(&"ledge_grab")
	elif p.sensor.is_holding_wall() and p.velocity.y > 0.0:
		p.sm.transition_to(&"wall_slide")
	elif _wants_air_dash(p):
		p.dash.run_dash_consumed = true
		p.sm.transition_to(&"dash")
	elif p.sm.current_name == &"dash" and p.dash.timer > 0.0:
		p.sm.transition_to(&"dash")
	elif p.velocity.y < 0.0:
		p.sm.transition_to(&"jump")
	else:
		p.sm.transition_to(&"fall")

#endregion

#region Grounded
func _update_grounded(p: Player) -> void:
	if p.sm.current_name == &"hallowing_buried":
		p.sm.transition_to(&"hallowing_buried")
	elif p.sm.current_name == &"hallowing_bury_enter":
		p.sm.transition_to(&"hallowing_bury_enter")
	elif p.hallowing_unlocked and Manager.inputs.is_pressed(p.ACTION_BEAM):
		# Chained re-entry while still holding S: skip enter hop.
		p.sm.transition_to(&"hallowing_buried")
	elif p.land_timer > 0.0:
		p.sm.transition_to(&"land")
	elif p.turn_timer > 0.0:
		# Fresh dash press interrupts turn (last action wins).
		if Manager.inputs.is_just_pressed(p.ACTION_RUN) and p.dash_unlocked:
			p.turn_timer = 0.0
			p.dash.run_active = true
			p.dash.run_dash_consumed = false
			p.sm.transition_to(&"dash")
		else:
			p.sm.transition_to(&"run_turn" if p.turn_is_run else &"turn")
	elif absf(p.velocity.x) < 8.0 and not (Manager.inputs.is_pressed(p.ACTION_RUN) and p.dash_unlocked):
		p.dash.run_active = false
		p.sm.transition_to(&"idle")
	elif p.dash.run_active or (Manager.inputs.is_pressed(p.ACTION_RUN) and p.dash_unlocked):
		p.dash.run_active = true
		# After a turn, restart dash cycle (but only once turn window ended).
		if (p.sm.current_name == &"turn" or p.sm.current_name == &"run_turn") and Manager.inputs.is_pressed(p.ACTION_RUN) and p.dash_unlocked:
			p.dash.run_dash_consumed = false
		_update_grounded_run(p)
	else:
		p.sm.transition_to(&"walk")

func _update_grounded_run(p: Player) -> void:
	if not p.dash.run_dash_consumed and p.sm.current_name != &"dash":
		p.dash.run_dash_consumed = true
		p.sm.transition_to(&"dash")
	elif p.sm.current_name == &"dash" and p.dash.timer > 0.0:
		p.sm.transition_to(&"dash")
	else:
		p.sm.transition_to(&"run")

func _update_ledge_getup_airborne(p: Player) -> void:
	if p.ledge.getup_timer > 0.0:
		p.sm.transition_to(&"ledge_getup")
	elif p.velocity.y < 0.0:
		p.sm.transition_to(&"jump")
	else:
		p.sm.transition_to(&"fall")

func _update_ledge_grab(p: Player) -> void:
	var away: bool = (p.ledge.wall_dir < 0 and p.input.axis > 0.1) or (p.ledge.wall_dir > 0 and p.input.axis < -0.1)
	var toward: bool = (p.ledge.wall_dir < 0 and p.input.axis < -0.1) or (p.ledge.wall_dir > 0 and p.input.axis > 0.1)
	var down: bool = p.input.down_held
	var can_climb: bool = p.ledge.grab_timer >= p.config.ledge_grab_min_time
	var getup_finish := Vector2(p.ledge.snap_position.x + float(p.ledge.wall_dir) * 18.0, p.ledge.snap_position.y - 34.0)
	var has_room := p.can_stand_at(getup_finish)
	if away or down:
		p.ledge.cooldown = p.config.ledge_grab_cooldown
		p.sm.transition_to(&"fall")
	elif toward and can_climb and has_room:
		p.sm.transition_to(&"ledge_getup")
	else:
		p.sm.transition_to(&"ledge_grab")

func _wants_air_dash(p:Player) -> bool:
	return p.dash.run_active and not p.dash.run_dash_consumed and p.sm.current_name != &"dash" and not p.dash.air_once
#endregion
