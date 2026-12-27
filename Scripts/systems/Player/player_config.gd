class_name PlayerConfig
extends Resource

#region Movement
@export_group("Movement")
## Maximum walking speed.
@export var walk_speed: float = 150.0
## Maximum running speed.
@export var run_speed: float = 270.0
## Ground acceleration (how quickly the player reaches target speed).
@export var accel_ground: float = 1800.0
## Air acceleration.
@export var accel_air: float = 1600.0
## Ground deceleration when no input is held.
@export var friction_ground: float = 2200.0
#endregion

#region Jump
@export_group("Jump")
## Downward gravity force.
@export var gravity: float = 1900.0
## Maximum falling speed.
@export var max_fall: float = 950.0
## Initial upward jump velocity.
## Initial upward jump velocity.
@export var jump_velocity: float = 620.0
## Jump initial velocity multiplier (b in v = b*v0-a*g*t).
@export var jump_velocity_multiplier: float = 1.0
## Gravity multiplier (a in v = b*v0-a*g*t).
@export var gravity_multiplier: float = 1.0
## Jump cut multiplier when releasing jump early (0-1).
@export var jump_cut: float = 0.45
## Coyote time window after leaving the ground.
@export var coyote_seconds: float = 0.10
## Jump buffer window before landing.
@export var buffer_seconds: float = 0.12
## Duration of the jump>fall transition animation.
@export var jump_trans_seconds: float = 0.12
#endregion
#region Air
@export_group("Air")
## the multiplier by which the velocity is multipled in air
@export var air_drag: float = 0.9
#endregion

#region Wall
@export_group("Wall")
## Maximum slide speed while holding into a wall.
@export var wall_slide_speed: float = 130.0
## Horizontal push when wall jumping.
@export var wall_jump_h: float = 220.0
## Vertical push when wall jumping.
@export var wall_jump_v: float = 590.0
## Time window after entering wall slide to perform a high wall jump.
@export var wall_slide_high_jump_window_seconds: float = 0.5
## Input lock duration after a wall jump.
@export var wall_lock_seconds: float = 0.08
#endregion

#region Wall Kick
@export_group("Wall Kick")
## Enables/disables the automatic wall kick.
@export var wall_kick_enabled: bool = false
## Cooldown between wall kicks.
@export var wall_kick_cooldown: float = 0.20
## Decision windup window before the kick fires.
@export var wall_kick_windup_seconds: float = 0.20
## Total wall kick state duration.
@export var wall_kick_seconds: float = 0.52
## Horizontal push away from the wall during the kick.
@export var wall_kick_h: float = 50.0
#endregion

#region Ground Feel
@export_group("Ground Feel")
## Landing state duration (squash/recovery).
@export var land_seconds: float = 0.18
## Ground turn animation duration.
@export var turn_seconds: float = 0.32
@export var run_turn_seconds: float = 0.64
#endregion

#region High Jump
@export_group("High Jump")
## Window to chain opposite direction + jump into a high jump.
@export var jump_decision_window: float = 0.09
## Jump decision window while running.
@export var jump_decision_window_run: float = 0.2
## Time to decay run jump decision window back to normal after leaving run.
@export var jump_decision_window_run_decay_seconds: float = 1.0
## Gravity scale during a high jump (lower = higher jump).
@export var jump_high_gravity_scale: float = 0.52
## Target horizontal speed during a high jump.
@export var turn_jump_h_speed: float = 60.0
## High jump animation/state duration.
@export var turn_jump_seconds: float = 0.525
## Horizontal acceleration during a high jump.
@export var turn_jump_accel: float = 2600.0
## Ceiling distance at which upward velocity is fully stopped during high jump.
@export var high_jump_ceiling_stop_distance: float = 56.0
#endregion

#region Beam
@export_group("Beam")
## Beam launch angle in degrees (0=forward, 90=up).
@export_range(0.0, 90.0, 1.0) var beam_angle_degrees: float = 45.0
## Beam travel speed.
@export var beam_speed: float = 1600.0
## Beam duration in seconds on initial activation.
@export var beam_initial_duration_seconds: float = 0.05
## Beam duration in seconds after a bounce.
@export var beam_bounce_duration_seconds: float = 0.2
## Speed multiplier for bounces when there is no 2-wall midpoint pair.
@export var beam_single_wall_bounce_speed_multiplier: float = 1.25
## Ceiling distance at which upward beam velocity is fully stopped.
@export var beam_ceiling_stop_distance: float = 60.0
## Horizontal speed multiplier for the final beam bounce converted to wall jump.
@export var beam_wall_jump_h_multiplier: float = 1.13
## Vertical speed multiplier for the final beam bounce converted to wall jump.
@export var beam_wall_jump_v_multiplier: float = 1.77
## Apex time (seconds) for the final beam midpoint launch.
@export var beam_wall_jump_apex_seconds: float = 0.7
## Target position ratio for final beam launch (0=start wall, 1=opposite wall).
@export_range(0.0, 2.0, 0.05) var beam_target_wall_ratio: float = 1.0
#endregion

#region Dash
@export_group("Dash")
## Dash duration.
@export var dash_seconds: float = 0.35
## Dash speed.
@export var dash_speed: float = 520.0
## Extra speed boost duration after dashing.
@export var dash_boost_seconds: float = 1.0
## Initial air-dash time with no gravity (level flight).
@export var dash_level_seconds: float = 0.18
#endregion

#region Ledge
@export_group("Ledge")
## Cooldown after dropping from a ledge.
@export var ledge_grab_cooldown: float = 0.15
## Minimum grab time before climbing up is allowed.
@export var ledge_grab_min_time: float = 0.2
## Y offset for the hand ledge-detection raycast.
@export var ledge_hand_y: float = -10.0
## Y offset for the head clearance raycast.
@export var ledge_head_y: float = -24.0
## Forward distance for ledge-detection raycasts.
@export var ledge_forward: float = 18.0
## Ledge climb animation duration.
@export var ledge_getup_seconds: float = 0.28
## Lock time after a ledge jump.
@export var ledge_jump_seconds: float = 0.30
#endregion

#region Hallowing Buried
@export_group("Hallowing Buried")
## Movement speed while buried.
@export var hallowing_buried_speed: float = 480.0
## Turn acceleration while buried (slippery direction change).
@export var hallowing_buried_turn_accel: float = 550.0
## Maximum time allowed in buried state.
@export var hallowing_buried_max_seconds: float = 1.0
## Initial buried lock time (cannot exit early).
@export var hallowing_buried_lock_seconds: float = 0.25
## Visual hop duration when entering buried state.
@export var hallowing_bury_enter_seconds: float = 0.28
## Visual flatten duration before disappearing underground.
@export var hallowing_bury_flatten_seconds: float = 0.12
## Collision hitbox height while buried (smaller allows passing through tight gaps).
@export var hallowing_hitbox_height: float = 10.0
#endregion

#region Visual
@export_group("Visual")
## Facing indicator distance in front of the player.
@export var facing_indicator_distance: float = 30.0
## Facing indicator radius.
@export var facing_indicator_radius: float = 4.0
## Base sprite scale.
@export var sprite_base_scale: float = 0.25
## Half visual sprite height (used for squash/lift).
@export var sprite_half_h: float = 16.0
#endregion
