class_name PlayerLedgeClimb
extends PlayerState

const DEFAULT_DURATION := 0.35
const RISE_PORTION := 0.55
const FLOOR_NUDGE_VELOCITY := 20.0

var _duration := DEFAULT_DURATION
var _elapsed := 0.0
var _start_pos := Vector2.ZERO
var _rise_pos := Vector2.ZERO
var _end_pos := Vector2.ZERO
var _jumped := false

func on_enter() -> void:
	player.velocity = Vector2.ZERO
	player.double_jump_ready = true

	var ap := player.animation_player
	if ap and ap.has_animation("ledge_climb"):
		force_anim("ledge_climb")
		_duration = maxf(ap.get_animation("ledge_climb").length, 0.05)
	else:
		_duration = DEFAULT_DURATION

	_elapsed = 0.0
	_jumped = false
	_start_pos = player.global_position

	var half := _collider_half_size()
	var ledge_point := player.ledge_climb_ray_cast.get_collision_point()
	var target_collider_center := Vector2(
		ledge_point.x + half.x * player.facing_direction,
		ledge_point.y - half.y
	)
	_end_pos = target_collider_center - player.player_collider.position
	_rise_pos = Vector2(_start_pos.x, _end_pos.y)

func physics_update(delta: float) -> void:
	player.is_sprinting = input.is_pressed("sprint") and stats.can_sprint

	_elapsed += delta
	var t := clampf(_elapsed / _duration, 0.0, 1.0)
	player.global_position = _sample_position(t)

	if input.is_just_pressed("jump") and not _jumped:
		_jumped = true
		switch_state("LedgeJump")
		return

	if _elapsed >= _duration:
		ensure_anim("idle")
		player.velocity = Vector2(0, FLOOR_NUDGE_VELOCITY)
		switch_state("Floor")

func _sample_position(t: float) -> Vector2:
	if t <= RISE_PORTION:
		var lt := ease(t / RISE_PORTION, -2.0)
		return Vector2(_start_pos.x, lerpf(_start_pos.y, _end_pos.y, lt))
	var lt := ease((t - RISE_PORTION) / (1.0 - RISE_PORTION), -2.0)
	return Vector2(lerpf(_start_pos.x, _end_pos.x, lt), _end_pos.y)

func _collider_half_size() -> Vector2:
	var shape := player.player_collider.shape
	if shape is CapsuleShape2D:
		return Vector2(shape.radius, shape.height * 0.5)
	if shape is RectangleShape2D:
		return shape.size * 0.5
	return Vector2.ZERO
