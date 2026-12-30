class_name Player
extends Entity


#region Constants
const ACTION_LEFT: String = "move_left"
const ACTION_RIGHT: String = "move_right"
const ACTION_JUMP: String = "jump"
const ACTION_RUN: String = "sprint"
const ACTION_DOWN: String = "move_down"
const ACTION_BEAM: String = "beam_skill"

#endregion

#region Configuration & Nodes
@export var config: PlayerConfig
@export var beam_unlocked: bool = false
@export var hallowing_unlocked: bool = false
@export var dash_unlocked: bool = false
@export var high_jump_unlocked: bool = false
@onready var visual: Sprite2D = $Visual
@onready var sensors_node: PlayerSensors = $Sensors
@onready var dust_burst: CPUParticles2D = $DustBurst
@onready var dash_trail: CPUParticles2D = $DashTrail
@onready var run_trail: CPUParticles2D = $RunTrail
@onready var wall_slide_dust: CPUParticles2D = $WallSlideDust
@onready var beam_burst:GPUParticles2D = $BeamBurst
@onready var hallowing_dust: CPUParticles2D = $HallowingDust
@onready var collision_shape: CollisionShape2D = $CollisionShape2D
@onready var sprite_material: ShaderMaterial = $Visual.material as ShaderMaterial
#endregion

#region Runtime State
var facing: int = 1
var land_timer: float = 0.0
var turn_timer: float = 0.0
var jump_trans_timer: float = 0.0
var last_safe_position: Vector2 = Vector2.ZERO
var _has_safe_position: bool = false
var beam_timer: float = 0.0
var beam_speed: float = 1600.0
var beam_predicted_next_wall_bounce: bool = false
var beam_prediction_pending: bool = false
var beam_convert_wall_jump: bool = false
var beam_bounce_count: int = 0
var beam_wall_xs: Array[float] = []
var beam_midpoint_timer: float = 0.0
var can_turn_jump: bool = true
var turn_is_run: bool = false
var jump_decision_window_run_factor: float = 0.0
var turn_from_facing: int = 1
var anim_clock: float = 0.0

var _normal_shape_size := Vector2(28, 30)
var _normal_collision_pos := Vector2.ZERO
var _hallowing_shape: RectangleShape2D

var input_locked: bool = false
var jump := PlayerRuntime.Jump.new()
var wall := PlayerRuntime.Wall.new()
var dash := PlayerRuntime.Dash.new()
var beam_skill := PlayerRuntime.BeamSkill.new()
var ledge := PlayerRuntime.Ledge.new()
var hallowing := PlayerRuntime.Hallowing.new()

#endregion

#region Components
var sm := PlatformerStateMachine.new()
var fx := PlayerFX.new()
var sensor := PlayerSensor.new()
var motor := PlayerMotor.new()
var jump_logic := PlayerJumpLogic.new()
var state_selector := PlayerStateSelector.new()
var input := PlayerInputFrame.new()
var old_ui;
#endregion

#region Lifecycle
func _ready() -> void:
	_ensure_input_actions()
	
	if config == null:
		config = PlayerConfig.new()
	
	_setup_collision_shapes()
	fx.setup(dust_burst, dash_trail, run_trail, wall_slide_dust, hallowing_dust,beam_burst, func() -> int: return facing)
	sensors_node.configure(config, self)
	sensors_node.set_facing(facing)
	sensor.setup(self, sensors_node)
	motor.setup(self)
	jump_logic.setup(self)
	max_health = Manager.save.read(["player","max_health"],5.0)
	health = max_health
	sm.init(self, {
		&"idle": IdleState.new(),
		&"walk": WalkState.new(),
		&"run": RunState.new(),
		&"dash": DashState.new(),
		&"land": LandState.new(),
		&"jump": JumpState.new(),
		&"fall": FallState.new(),
		&"wall_slide": WallSlideState.new(),
		&"wall_jump": WallJumpState.new(),
		&"wall_kick": WallKickState.new(),
		&"turn": TurnState.new(),
		&"run_turn": RunTurnState.new(),
		&"ledge_grab": LedgeGrabState.new(),
		&"ledge_jump": LedgeJumpState.new(),
		&"turn_jump": TurnJumpState.new(),
		&"ledge_getup": LedgeGetupState.new(),
		&"hallowing_buried": HallowingBuriedState.new(),
		&"hallowing_bury_enter": HallowingBuryEnterState.new(),
		&"beam": BeamState.new(),
	}, &"idle")

#endregion
#region Input
func _ensure_input_actions() -> void:
	if not InputMap.has_action(ACTION_BEAM):
		InputMap.add_action(ACTION_BEAM)
		var ev := InputEventKey.new()
		ev.physical_keycode = KEY_S
		InputMap.action_add_event(ACTION_BEAM, ev)

func _read_input() -> PlayerInputFrame:
	if input_locked:
		return PlayerInputFrame.new()
	var inputs := Manager.inputs
	
	var dir_pressed: int = 0
	if inputs.is_just_pressed(ACTION_RIGHT):
		dir_pressed = 1
	elif inputs.is_just_pressed(ACTION_LEFT):
		dir_pressed = -1
	
	return PlayerInputFrame.new(
		inputs.get_axis(ACTION_LEFT, ACTION_RIGHT),
		inputs.is_just_pressed(ACTION_JUMP),
		inputs.is_just_released(ACTION_JUMP),
		inputs.is_just_pressed(ACTION_RUN),
		inputs.is_pressed(ACTION_DOWN),
		dir_pressed)

#endregion

#region Physics & State Orchestration
func _physics_process(delta: float) -> void:
	if input_locked:
		input = PlayerInputFrame.new()
		velocity.x = 0.0
		return

	input = _read_input()

	var run_held := Manager.inputs.is_pressed(ACTION_RUN) and dash_unlocked
	if input.run_pressed and dash_unlocked:
		dash.run_active = true
		dash.run_dash_consumed = false
	if run_held:
		dash.run_active = true
		
	else:
		dash.run_active = false

	_tick_timers(delta)
	var skill_pressed := Manager.inputs.is_just_pressed(ACTION_BEAM)
	if skill_pressed:
		beam_skill.pressed = true
	if Manager.inputs.is_just_released(ACTION_BEAM):
		beam_skill.pressed = false
	if input.jump_pressed:
		beam_skill.consumed = false
	
	if skill_pressed and sm.current_name != &"beam" and is_on_floor() and sm.current_name != &"hallowing_buried" and sm.current_name != &"hallowing_bury_enter":
		if hallowing_unlocked:
			sm.transition_to(&"hallowing_bury_enter")
	if sm.current_name != &"beam":
		jump_logic.handle_jump(input)
	sm.physics_update(delta)

	var was_airborne: bool = not is_on_floor()
	if sm.current_name == &"beam":
		# Beam handles its own movement/bounce.
		var remaining := delta
		while remaining > 0.0 and sm.current_name == &"beam":
			if velocity == Vector2.ZERO:
				break
			var step := minf(remaining, 1.0 / 120.0)
			var col := move_and_collide(velocity * step)
			if col:
				var n := col.get_normal()
				var is_wall := _is_vertical_wall(n)
				var collider := col.get_collider()
				var is_reflect := _is_beam_bounceable_surface(collider)
				if not is_reflect:
					if is_wall:
						# Non-reflect wall: exit beam with parabola (same as beam end).
						record_beam_wall_hit(col)
						if beam_wall_xs.size() >= 2:
							_convert_beam_bounce_to_midpoint_jump(n)
						else:
							_convert_beam_bounce_to_wall_jump(n)
						break
					# No interaction with non-reflect ceiling/floor: slide and continue.
					velocity = velocity.slide(n)
				else:
					# Reflective surface (any orientation): bounce.
					if is_wall and beam_prediction_pending:
						print("[beam] ACTUAL: wall bounce happened | predicted_next_wall_bounce=", beam_predicted_next_wall_bounce, " pos=", col.get_position(), " normal=", n)
						beam_prediction_pending = false
					if is_wall:
						record_beam_wall_hit(col)
					# At bounce start: if no next reflect surface bounce, convert to midpoint/wall jump.
					var bounced_vel := _beam_bounce_velocity(n)
					if beam_wall_xs.size() < 2:
						bounced_vel = bounced_vel.normalized() * (config.beam_speed * config.beam_single_wall_bounce_speed_multiplier)
					var time_budget := config.beam_bounce_duration_seconds
					var next_dist := bounced_vel.length() * time_budget
					var origin := col.get_position() + n * 1.0
					var will_bounce_again := sensors_node.predict_beam_hits_vertical_wall(origin, bounced_vel, next_dist)
					beam_predicted_next_wall_bounce = will_bounce_again
					beam_prediction_pending = true
					print("[beam] PREDICT next_wall_bounce=", will_bounce_again, " dist=", next_dist, " from=", origin, " vel=", bounced_vel)
					# First compatible bounce is always normal; parabola-exit check applies from 2nd bounce onward.
					if beam_bounce_count > 0 and not will_bounce_again:
						if beam_wall_xs.size() >= 2:
							_convert_beam_bounce_to_midpoint_jump(n)
						else:
							_convert_beam_bounce_to_wall_jump(n)
						break
					# Normal beam bounce.
					beam_bounce_count += 1
					var before := velocity
					velocity = bounced_vel
					beam_timer = config.beam_bounce_duration_seconds
					facing = 1 if velocity.x >= 0.0 else -1
					sensors_node.set_facing(facing)
					print("[beam] bounce normal=", n, " before=", before, " after=", velocity, " collider=", col.get_collider(), " bounce_count=", beam_bounce_count)
					# Consume remainder along bounced direction to avoid sticking.
					var rem := col.get_remainder().length()
					if rem > 0.001 and velocity.length_squared() > 0.000001:
						var col2 := move_and_collide(velocity.normalized() * rem)
						if col2:
							print("[beam] bounce2 normal=", col2.get_normal(), " rem_len=", rem)
			remaining -= step
	else:
		move_and_slide()

	if was_airborne and is_on_floor() and velocity.y >= 0.0:
		land_timer = config.land_seconds
		jump_trans_timer = 0.0
		wall.reset_on_land()
		dash.reset_on_land()
		beam_skill.reset_on_land()
		jump.reset_on_land()
		# If still sprinting on landing, restart the dash cycle.
		#if dash.run_active and Manager.inputs.is_pressed(ACTION_RUN) and dash_unlocked:
		#	dash.run_dash_consumed = false

	sensors_node.set_facing(facing)
	fx.update_positions(facing, sensor.wall_normal_x())

	if sensor.should_wall_kick():
		sm.transition_to(&"wall_kick")
	if is_on_floor() and sm.current_name != &"beam":
		last_safe_position = global_position
		_has_safe_position = true
	state_selector.update(self)


func _tick_timers(delta: float) -> void:
	
	land_timer = maxf(0.0, land_timer - delta)
	turn_timer = maxf(0.0, turn_timer - delta)
	jump_trans_timer = maxf(0.0, jump_trans_timer - delta)
	jump.tick(delta, is_on_floor(), config.coyote_seconds)
	wall.tick(delta)
	dash.tick(delta)
	ledge.tick(delta)
	beam_midpoint_timer = maxf(0.0, beam_midpoint_timer - delta)
	_update_jump_decision_window_factor(delta)

func _update_jump_decision_window_factor(delta: float) -> void:
	var running := sm != null and sm.current_name == &"run"
	if running:
		jump_decision_window_run_factor = 1.0
	else:
		var decay := maxf(config.jump_decision_window_run_decay_seconds, 0.001)
		jump_decision_window_run_factor = maxf(0.0, jump_decision_window_run_factor - delta / decay)

func current_jump_decision_window() -> float:
	var base := config.jump_decision_window
	var run_w := config.jump_decision_window_run
	return lerpf(base, run_w, clampf(jump_decision_window_run_factor, 0.0, 1.0))

#endregion


#region Beam
func _is_vertical_wall(normal: Vector2) -> bool:
	return absf(normal.x) > 0.5 and absf(normal.y) <= 0.5

func _is_beam_bounceable_surface(collider: Object) -> bool:
	# Only white beam-reflect blocks bounce the beam.
	if collider == null:
		return false
	if collider is Node and (collider as Node).has_meta("block_type"):
		var t := StringName(str((collider as Node).get_meta("block_type")))
		return t == &"beam_reflect"
	return false

func _beam_bounce_velocity(normal: Vector2) -> Vector2:
	var angle := deg_to_rad(config.beam_angle_degrees)
	var dir_x := signf(velocity.x)
	if dir_x == 0.0:
		dir_x = float(facing)
	var dir_y := signf(velocity.y)
	if dir_y == 0.0:
		dir_y = -1.0
	if _is_vertical_wall(normal):
		dir_x = -dir_x
	else:
		# Floor/other surface: flip vertical component.
		dir_y = -dir_y
	return Vector2(cos(angle) * dir_x, sin(angle) * dir_y).normalized() * config.beam_speed

func record_beam_wall_hit(collision: KinematicCollision2D) -> void:
	var x := collision.get_position().x
	beam_wall_xs.append(x)
	if beam_wall_xs.size() > 2:
		beam_wall_xs.remove_at(0)
	print("[beam] wall_xs=", beam_wall_xs, " mid_x=", beam_mid_x())

func beam_mid_x() -> float:
	if beam_wall_xs.size() < 2:
		return global_position.x
	return (beam_wall_xs[0] + beam_wall_xs[1]) * 0.5

func _convert_beam_bounce_to_midpoint_jump(normal: Vector2) -> void:
	# Last beam bounce: launch so apex lands at 3/4 point in travel direction after 0.5s.
	beam_convert_wall_jump = true
	beam_prediction_pending = false
	var t_apex: float = config.beam_wall_jump_apex_seconds if config != null else 0.7
	var gravity: float = (config.gravity * config.gravity_multiplier) if config != null else 1900.0
	var a := beam_wall_xs[0]
	var b := beam_wall_xs[1]
	var left_x := minf(a, b)
	var right_x := maxf(a, b)
	var dir := 1.0 if normal.x >= 0.0 else -1.0 # launch direction (away from wall)
	# 0=start wall, 1=opposite wall (4/4), 2=beyond opposite wall.
	var ratio: float = config.beam_target_wall_ratio if config != null else 1.0
	var target_x := left_x + ratio * (right_x - left_x) if dir > 0.0 else right_x - ratio * (right_x - left_x)
	var dx := target_x - global_position.x
	velocity.x = dx / t_apex
	velocity.y = -gravity * t_apex
	beam_midpoint_timer = t_apex
	facing = 1 if velocity.x >= 0.0 else (-1 if velocity.x < 0.0 else (1 if normal.x > 0.0 else -1))
	sensors_node.set_facing(facing)
	wall.lock = 0.0
	wall.jump_timer = 0.0
	jump.buffer = 0.0
	jump.coyote = 0.0
	jump.high = false
	jump.turn_jump_timer = 0.0
	dash.refresh_air_dash()
	beam_skill.refresh_air()
	fx.set_wall_slide(false)
	fx.set_dash(false)
	fx.play_jump()
	fx.spawn_dust(0.9)
	print("[beam] last bounce -> target jump target_x=", target_x, " dx=", dx, " dir=", dir, " walls=", beam_wall_xs, " vel=", velocity, " t_apex=", t_apex)
	sm.transition_to(&"fall")

func _convert_beam_bounce_to_wall_jump(normal: Vector2) -> void:
	# Fallback when no midpoint pair is available.
	beam_convert_wall_jump = true
	beam_prediction_pending = false
	var h_mult := config.beam_wall_jump_h_multiplier if config != null else 1.6
	var v_mult := config.beam_wall_jump_v_multiplier if config != null else 1.1
	velocity.x = normal.x * config.wall_jump_h * h_mult
	velocity.y = -config.wall_jump_v * v_mult
	facing = 1 if normal.x > 0.0 else -1
	sensors_node.set_facing(facing)
	wall.lock = 0.0
	wall.jump_timer = 0.0
	jump.buffer = 0.0
	jump.coyote = 0.0
	jump.high = false
	jump.turn_jump_timer = 0.0
	dash.refresh_air_dash()
	beam_skill.refresh_air()
	fx.set_wall_slide(false)
	fx.set_dash(false)
	fx.play_jump()
	fx.spawn_dust(0.9)
	print("[beam] last bounce -> wall jump(normal fallback) normal=", normal, " vel=", velocity)
	sm.transition_to(&"fall")
#endregion

#region Hallowing Collision
func _setup_collision_shapes() -> void:
	if collision_shape == null or collision_shape.shape == null:
		return
	var base := collision_shape.shape as RectangleShape2D
	if base == null:
		return
	# Duplicate to avoid mutating shared resource.
	var unique := base.duplicate() as RectangleShape2D
	collision_shape.shape = unique
	_normal_shape_size = unique.size
	_normal_collision_pos = collision_shape.position
	var flat_h: float = config.hallowing_hitbox_height if config != null else 10.0
	_hallowing_shape = RectangleShape2D.new()
	_hallowing_shape.size = Vector2(_normal_shape_size.x, flat_h)

func set_hallowing_collision(active: bool) -> void:
	if collision_shape == null:
		return
	if active:
		if _hallowing_shape == null:
			_setup_collision_shapes()
		if _hallowing_shape == null:
			return
		collision_shape.shape = _hallowing_shape
		var offset_y := (_normal_shape_size.y - _hallowing_shape.size.y) * 0.5
		collision_shape.position = _normal_collision_pos + Vector2(0.0, offset_y)
	else:
		var normal := RectangleShape2D.new()
		normal.size = _normal_shape_size
		collision_shape.shape = normal
		collision_shape.position = _normal_collision_pos

func can_stand_up() -> bool:
	return can_stand_at(global_position)

func can_stand_at(global_pos: Vector2) -> bool:
	if collision_shape == null:
		return true
	var space := get_world_2d().direct_space_state
	if space == null:
		return true
	var normal := RectangleShape2D.new()
	normal.size = _normal_shape_size
	var params := PhysicsShapeQueryParameters2D.new()
	params.shape = normal
	params.transform = Transform2D(0.0, global_pos + _normal_collision_pos)
	params.collide_with_bodies = true
	params.collide_with_areas = false
	params.exclude = [self.get_rid()]
	var result := space.intersect_shape(params, 1)
	return result.is_empty()
#endregion
#region Visual Update
func _process(delta: float) -> void:
	if input_locked:
		input = PlayerInputFrame.new()
		velocity.x = 0.0
		return

	anim_clock += delta
	
	var anim: String = sm.current_state.animation(self) if sm.current_state != null else "idle"
	var buried: bool = sm.current_name == &"hallowing_buried"
	var buried_ratio: float = 1.0
	$AnimationPlayer.play(anim)
	$Visual.flip_h = facing>0
	if buried and config != null:
		buried_ratio = clampf(hallowing.buried_timer / config.hallowing_buried_max_seconds, 0.0, 1.0)
#endregion
func lock_input() -> void:
	input_locked = true
func unlock_input() -> void:
	input_locked = false
func show_UI(ui: PackedScene):
	var newui = ui.instantiate()
	$NPC_UI.add_child(newui)
	if old_ui != null:
		old_ui.queue_free()
	old_ui = newui
	lock_input()

func _on_damage_col_area_entered(area: Area2D) -> void:
	print("enterecd",area)
	_handle_damage(area)

func _on_damage_col_body_entered(body: Node2D) -> void:
	_handle_damage(body)

func _handle_damage(source: Node) -> void:
	if input_locked or source == null:
		return
	if source.is_in_group("env_damage"):
		_apply_damage_knockback(source)
		await get_tree().create_timer(0.2).timeout
		_respawn_at_safe()
	elif source.is_in_group("damage"):
		_apply_damage_knockback(source)

func _apply_damage_knockback(source: Node) -> void:
	health = maxf(0.0, health - 1.0)
	if health <= 0.0:
		_respawn_at_safe()
		return
	var src_pos: Vector2 = global_position
	if source is Node2D:
		src_pos = (source as Node2D).global_position
	var dir := signf(global_position.x - src_pos.x)
	if dir == 0.0:
		dir = float(-facing)
	velocity.x = dir * 250.0
	velocity.y = -300.0
	if is_on_floor():
		sm.transition_to(&"jump")

func _respawn_at_safe() -> void:
	print("respawning",_has_safe_position,last_safe_position)
	if _has_safe_position:
		print("respawned at ",last_safe_position)
		global_position = last_safe_position
	velocity = Vector2.ZERO
	jump.reset_on_land()
	dash.reset_on_land()
	wall.reset_on_land()
	beam_skill.reset_on_land()
	beam_wall_xs.clear()
	beam_bounce_count = 0
	beam_prediction_pending = false
	sm.transition_to(&"idle")
