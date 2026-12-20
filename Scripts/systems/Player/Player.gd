class_name Player
extends CharacterBody2D

@export var stats: PlayerStats
@onready var sprite = $Sprite2D
@onready var animation_player: AnimationPlayer = $AnimationPlayer
@onready var player_collider: CollisionShape2D = $CollisionShape2D
@onready var ledge_climb_ray_cast: RayCast2D = $ledge_grab_ray
@onready var ledge_space_ray_cast: RayCast2D = $ledge_pace
@onready var wall_slide_ray_cast: RayCast2D = $wallclimbray

var input_system: InputSystem
var state_machine: StateMachine

var double_jump_ready := false
var dash_ready := false
var facing_direction := 1.0
var saved_position := Vector2.ZERO
var dash_jump_buffer := false
var is_sprinting := false

var coyote_time_left := 0.0
var float_cooldown_time_left := 0.0
var dash_cooldwon_time_left := 0.0

func _ready() -> void:
	await get_tree().process_frame
	input_system = Manager.inputs
	if input_system == null:
		push_error("player: inputSystem not found")
	if stats == null:
		stats = PlayerStats.new()
		push_warning("player: no stats resource assigned  using defaults")
	ledge_climb_ray_cast.add_exception(self)
	_setup_states()

func _physics_process(delta: float) -> void:
	coyote_time_left = maxf(coyote_time_left - delta, 0.0)
	float_cooldown_time_left = maxf(float_cooldown_time_left - delta, 0.0)
	dash_cooldwon_time_left = maxf(dash_cooldwon_time_left - delta, 0.0)
	move_and_slide()

func _setup_states() -> void:
	state_machine = StateMachine.new()
	add_child(state_machine)
	state_machine.default_state = "Fall"
	state_machine.add_state("Fall", PlayerFall.new())
	state_machine.add_state("Floor", PlayerFloor.new())
	state_machine.add_state("Jump", PlayerJump.new())
	state_machine.add_state("DoubleJump", PlayerDoubleJump.new())
	state_machine.add_state("Float", PlayerFloat.new())
	state_machine.add_state("LedgeClimb", PlayerLedgeClimb.new())
	state_machine.add_state("LedgeJump", PlayerLedgeJump.new())
	state_machine.add_state("WallSlide", PlayerWallSlide.new())
	state_machine.add_state("WallJump", PlayerWallJump.new())
	state_machine.add_state("WallClimb", PlayerWallClimb.new())
	state_machine.add_state("Dash", PlayerDash.new())
	state_machine.add_state("Turning", PlayerTurning.new())
	state_machine.start("Fall")

func start_coyote() -> void:
	coyote_time_left = stats.coyote_time

func stop_coyote() -> void:
	coyote_time_left = 0.0

func start_float_cooldown() -> void:
	float_cooldown_time_left = stats.float_cooldown

func start_dash_cooldown() -> void:
	dash_cooldwon_time_left = stats.dash_cooldwon

func handle_movement(input_direction: float = 0.0, horizontal_velocity: float = -1.0, step: float = -1.0) -> void:
	if input_direction == 0.0:
		input_direction = signf(input_system.get_axis("move_left", "move_right"))
	if horizontal_velocity < 0.0:
		horizontal_velocity = stats.walk_velocity
	if step < 0.0:
		step = stats.walk_velocity
	set_facing_direction(input_direction)
	velocity.x = move_toward(velocity.x, input_direction * horizontal_velocity, step)

func handle_sprint(delta: float) -> void:
	handle_movement(facing_direction, stats.sprint_velocity, stats.sprint_acceleration * delta)
	is_sprinting = input_system.is_pressed("sprint") and not is_on_wall() and stats.can_sprint

func set_facing_direction(direction: float) -> void:
	if direction:
		sprite.flip_h = direction > 0
		facing_direction = direction
		ledge_climb_ray_cast.position.x = direction * absf(ledge_climb_ray_cast.position.x)
		ledge_climb_ray_cast.target_position.x = direction * absf(ledge_climb_ray_cast.target_position.x)
		ledge_climb_ray_cast.force_raycast_update()
		wall_slide_ray_cast.position.x = direction * absf(wall_slide_ray_cast.position.x)
		wall_slide_ray_cast.target_position.x = direction * absf(wall_slide_ray_cast.target_position.x)
		wall_slide_ray_cast.force_raycast_update()

func is_input_toward_facing() -> bool:
	return signf(input_system.get_axis("move_left", "move_right")) == facing_direction

func is_input_against_facing() -> bool:
	return signf(input_system.get_axis("move_left", "move_right")) == -facing_direction

func is_ledge() -> bool:
	return is_on_wall_only() and ledge_climb_ray_cast.is_colliding() and ledge_climb_ray_cast.get_collision_normal().is_equal_approx(Vector2.UP)

func is_space() -> bool:
	ledge_space_ray_cast.global_position = ledge_climb_ray_cast.get_collision_point()
	ledge_space_ray_cast.force_raycast_update()
	return not ledge_space_ray_cast.is_colliding()

func ledge_climb_offset() -> Vector2:
	var shape := player_collider.shape
	if shape is CapsuleShape2D:
		return Vector2(shape.radius * 2.0, -shape.height * 0.5)
	if shape is RectangleShape2D:
		return Vector2(shape.size.x, -shape.size.y * 0.5)
	return Vector2.ZERO

func can_wall_slide() -> bool:
	return is_on_wall_only() and wall_slide_ray_cast.is_colliding() and stats.can_wall_slide

func force_state(state_name: String) -> void:
	if state_machine:
		state_machine.switch_state(state_name)

func kill_current_state() -> void:
	if state_machine:
		state_machine.kill_current()
func collider_half_size() -> Vector2:
	var shape := player_collider.shape
	if shape is CapsuleShape2D:
		return Vector2(shape.radius, shape.height * 0.5)
	if shape is RectangleShape2D:
		return shape.size * 0.5
	return Vector2.ZERO
