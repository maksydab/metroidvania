class_name PlayerStats
extends Resource

@export_group("Abilitiies")
@export var can_dubble_jump: bool = true
@export var can_dash: bool = true
@export var can_float: bool = true
@export var can_wall_slide: bool = true
@export var can_wall_climb: bool = true
@export var can_ledge_climb: bool = true
@export var can_sprint: bool = true

@export_group("Timers")
@export var coyote_time: float = 0.15
@export var float_cooldown: float = 1.0
@export var dash_cooldwon: float = 0.5

@export_group("Movement")
@export var walk_velocity: float = 250.0
@export var sprint_velocity: float = 400.0
@export var sprint_acceleration: float = 1800.0

@export_group("Jump")
@export var jump_velocity: float = -600.0
@export var jump_deceleration: float = 1500.0
@export var double_jump_velocity: float = -450.0
@export var ledge_jump_velocity: float = -500.0

@export_group("Gravity")
@export var fall_gravity: float = 1500.0
@export var fall_velocity: float = 1200.0

@export_group("Float")
@export var float_gravity: float = 200.0
@export var float_velocity: float = 100.0
@export var float_acceleration: float = 700.0

@export_group("Wall")
@export var wall_slide_gravity: float = 300.0
@export var wall_slide_velocity: float = 500.0
@export var wall_jump_length: float = 30.0
@export var wall_jump_velocity: float = -500.0
@export var wall_climb_velocity: float = -300.0
@export var wall_climb_length: float = 65.0

@export_group("Dash")
@export var dash_length: float = 100.0
@export var dash_velocity: float = 600.0
