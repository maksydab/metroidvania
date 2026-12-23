@tool
class_name PlatformerCamera
extends Camera2D

#region Constants
const DEAD_ZONE_X: float = 64.0
const DEAD_ZONE_Y_UP: float = 72.0
const DEAD_ZONE_Y_DOWN: float = 40.0
const LOOK_AHEAD_BASE: float = 70.0
const LOOK_AHEAD_VEL_FACTOR: float = 0.15
const LOOK_AHEAD_X: float = 110.0
const LOOK_AHEAD_Y_UP: float = 70.0
const LOOK_AHEAD_Y_DOWN: float = 90.0
const LOOK_AHEAD_BLEND: float = 8.0
const FOLLOW_SPEED: float = 6.0
#endregion

#region State
@export var world_rect := Rect2(0.0, 0.0, 3200.0, 900.0)
var target: CharacterBody2D
var lead_x: float = 0.0
var editor_mode: bool = false
var _dragging: bool = false
var _drag_last_mouse := Vector2.ZERO
var editor_zoom_min: float = 0.25
var editor_zoom_max: float = 4.0
var editor_pan_speed: float = 800.0
var camera_regions: Array = []
var camera_limits: Array = []
var _default_zoom := Vector2(1.5, 1.5)
var _active_region_index: int = -1
#endregion

#region Lifecycle
func _ready() -> void:
	if Engine.is_editor_hint():
		return
	process_callback = Camera2D.CAMERA2D_PROCESS_PHYSICS
	target = get_node_or_null("../Player") as CharacterBody2D
	make_current()
	if target != null:
		position = _clamp_position(target.global_position + _look_ahead(0.0))

func _unhandled_input(event: InputEvent) -> void:
	if not editor_mode:
		return
	if event is InputEventMouseButton:
		var mb := event as InputEventMouseButton
		if mb.button_index == MOUSE_BUTTON_MIDDLE or mb.button_index == MOUSE_BUTTON_RIGHT:
			_dragging = mb.pressed
			_drag_last_mouse = mb.position
		elif mb.button_index == MOUSE_BUTTON_WHEEL_UP and mb.pressed:
			_apply_zoom(1.1)
		elif mb.button_index == MOUSE_BUTTON_WHEEL_DOWN and mb.pressed:
			_apply_zoom(1.0 / 1.1)
	elif event is InputEventMouseMotion and _dragging:
		var mm := event as InputEventMouseMotion
		var delta: Vector2 = mm.position - _drag_last_mouse
		_drag_last_mouse = mm.position
		position -= delta / maxf(zoom.x, 0.001)
#endregion

#region Update
func _physics_process(delta: float) -> void:
	if Engine.is_editor_hint():
		return
	if editor_mode:
		_update_editor_camera(delta)
		return
	if target == null:
		return

	var region: Variant = _get_active_region()
	if region != null:
		_apply_region_camera(region, delta)
		return

	_active_region_index = -1
	var focus: Vector2 = target.global_position + _look_ahead(delta)
	var diff: Vector2 = focus - global_position
	var step := Vector2.ZERO
	if absf(diff.x) > DEAD_ZONE_X:
		step.x = diff.x - signf(diff.x) * DEAD_ZONE_X
	var dead_y: float = DEAD_ZONE_Y_DOWN if diff.y > 0.0 else DEAD_ZONE_Y_UP
	if absf(diff.y) > dead_y:
		step.y = diff.y - signf(diff.y) * dead_y
	var desired: Vector2 = _clamp_position(global_position + step)
	var blend: float = 1.0 - exp(-FOLLOW_SPEED * delta)
	position = _clamp_position(position.lerp(desired, blend))
	var zblend: float = 1.0 - exp(-4.0 * delta)
	zoom = zoom.lerp(_default_zoom, zblend)
	position = _constrain_to_limits(position, zoom)

func _update_editor_camera(delta: float) -> void:
	var move := Vector2.ZERO
	if Input.is_key_pressed(KEY_A) or Input.is_key_pressed(KEY_LEFT):
		move.x -= 1.0
	if Input.is_key_pressed(KEY_D) or Input.is_key_pressed(KEY_RIGHT):
		move.x += 1.0
	if Input.is_key_pressed(KEY_W) or Input.is_key_pressed(KEY_UP):
		move.y -= 1.0
	if Input.is_key_pressed(KEY_S) or Input.is_key_pressed(KEY_DOWN):
		move.y += 1.0
	if move != Vector2.ZERO:
		position += move.normalized() * editor_pan_speed * delta / maxf(zoom.x, 0.001)
#endregion

#region Helpers
func set_world_size(size: Vector2) -> void:
	world_rect = Rect2(Vector2.ZERO, size)

func set_camera_regions(regions: Array) -> void:
	camera_regions = regions

func set_camera_limits(limits: Array) -> void:
	camera_limits = limits

func set_editor_mode(active: bool) -> void:
	editor_mode = active
	_dragging = false
	if not editor_mode:
		# Return to player.
		zoom = _default_zoom
		lead_x = 0.0
		_active_region_index = -1
		if target != null:
			position = _clamp_position(target.global_position)

func _apply_zoom(factor: float) -> void:
	var z := clampf(zoom.x * factor, editor_zoom_min, editor_zoom_max)
	zoom = Vector2(z, z)

func _get_active_region() -> Variant:
	if target == null:
		return null
	for i in camera_regions.size():
		var r = camera_regions[i]
		if r == null:
			continue
		var rect := Rect2(r.position - r.size * 0.5, r.size)
		if rect.has_point(target.global_position):
			_active_region_index = i
			return r
	_active_region_index = -1
	return null

func _apply_region_camera(region, delta: float) -> void:
	var view_size: Vector2 = get_viewport_rect().size
	if view_size.x <= 0.0 or view_size.y <= 0.0:
		return
	var zx: float = view_size.x / maxf(region.size.x, 1.0)
	var zy: float = view_size.y / maxf(region.size.y, 1.0)
	var z: float = minf(zx, zy)
	z = clampf(z, editor_zoom_min, editor_zoom_max)
	var target_zoom := Vector2(z, z)
	var target_pos: Vector2 = region.position
	var blend: float = 1.0 - exp(-5.0 * delta)
	position = position.lerp(target_pos, blend)
	zoom = zoom.lerp(target_zoom, blend)
	position = _constrain_to_limits(position, zoom)

func _look_ahead(delta: float) -> Vector2:
	var v: Vector2 = target.velocity
	var dir: int = 1
	if absf(v.x) > 20.0:
		dir = 1 if v.x > 0.0 else -1
	else:
		var player := target as Player
		if player != null:
			dir = player.facing
	var target_lead: float = float(dir) * (LOOK_AHEAD_BASE + absf(v.x) * LOOK_AHEAD_VEL_FACTOR)
	lead_x = lerpf(lead_x, target_lead, 1.0 - exp(-LOOK_AHEAD_BLEND * delta))
	var x: float = clampf(lead_x, -LOOK_AHEAD_X, LOOK_AHEAD_X)
	var y_limit: float = LOOK_AHEAD_Y_DOWN if v.y > 0.0 else LOOK_AHEAD_Y_UP
	var y: float = clampf(v.y * 0.12, -y_limit, y_limit)
	return Vector2(x, y)

func _clamp_position(candidate: Vector2) -> Vector2:
	# No bounds: follow player everywhere.
	return candidate

func _constrain_to_limits(pos: Vector2, z: Vector2) -> Vector2:
	if camera_limits.is_empty():
		return pos
	var view_size := get_viewport_rect().size
	if view_size.x <= 0.0 or view_size.y <= 0.0:
		return pos
	var half := (view_size / Vector2(maxf(z.x, 0.001), maxf(z.y, 0.001))) * 0.5
	var out := pos
	for i in range(4):
		var moved := false
		for limit_obj in camera_limits:
			if limit_obj == null:
				continue
			var lr := Rect2(limit_obj.position - limit_obj.size * 0.5, limit_obj.size)
			var vr := Rect2(out - half, half * 2.0)
			if not vr.intersects(lr):
				continue
			var push_left := vr.end.x - lr.position.x
			var push_right := lr.end.x - vr.position.x
			var push_up := vr.end.y - lr.position.y
			var push_down := lr.end.y - vr.position.y
			var min_push := push_left
			var dir := Vector2(-push_left, 0.0)
			if push_right < min_push:
				min_push = push_right
				dir = Vector2(push_right, 0.0)
			if push_up < min_push:
				min_push = push_up
				dir = Vector2(0.0, -push_up)
			if push_down < min_push:
				min_push = push_down
				dir = Vector2(0.0, push_down)
			out += dir
			moved = true
		if not moved:
			break
	return out
#endregion
