class_name PlayerAnimator
extends Node2D

## Visual animation backend for the player.
## Applies procedural squash/stretch/offset animation and draws debug/placeholder markers.
## Swap this component for an AnimationPlayer-backed implementation later.

#region Static Helpers
static func pose(sx: float = 1.0, sy: float = 1.0, rot_deg: float = 0.0, y_offset: float = 0.0, extras: Dictionary = {}) -> Dictionary:
	var d := {"sx": sx, "sy": sy, "rot_deg": rot_deg}
	if not is_zero_approx(y_offset):
		d["y_offset"] = y_offset
	for k in extras.keys():
		d[k] = extras[k]
	return d

#endregion

#region State
var visual: Sprite2D
var config: PlayerConfig

var deform_scale := Vector2.ONE
var deform_rot: float = 0.0
var deform_lift: float = 0.0
var deform_skew: float = 0.0

var _facing: int = 1
var _show_buried_marker: bool = false
var _buried_ratio: float = 1.0

var _hands_visible: bool = false
var _hand_l := Vector2(-14.0, 2.0)
var _hand_r := Vector2(14.0, 2.0)
var _hand_l_target := Vector2(-14.0, 2.0)
var _hand_r_target := Vector2(14.0, 2.0)
var _hand_radius: float = 4.0
#endregion

#region Setup
func setup(p_visual: Sprite2D, p_config: PlayerConfig) -> void:
	visual = p_visual
	config = p_config
	if visual != null and config != null:
		visual.scale = Vector2(config.sprite_base_scale, config.sprite_base_scale)
		visual.position = Vector2.ZERO
		visual.rotation = 0.0
	queue_redraw()

#endregion

#region Animation Update
func apply(anim: Dictionary, facing: int, delta: float, buried_marker: bool = false, buried_ratio: float = 1.0) -> void:
	if visual == null or config == null:
		return
	_facing = facing
	_show_buried_marker = buried_marker
	_buried_ratio = clampf(buried_ratio, 0.0, 1.0)

	var sx: float = float(anim.get("sx", 1.0))
	var sy: float = float(anim.get("sy", 1.0))
	var rot_deg: float = float(anim.get("rot_deg", 0.0))
	var y_offset: float = float(anim.get("y_offset", 0.0))
	var skew_deg: float = float(anim.get("skew_deg", 0.0))
	var facing_override: int = int(anim.get("facing_override", facing))
	if anim.has("sx_override"):
		sx = float(anim["sx_override"])

	_hands_visible = bool(anim.get("hands_visible", false))
	var dir := float(facing_override)
	var hl = anim.get("hand_l", Vector2(-14.0, 2.0)) as Vector2
	var hr = anim.get("hand_r", Vector2(14.0, 2.0)) as Vector2
	_hand_l_target = Vector2(hl.x * dir, hl.y)
	_hand_r_target = Vector2(hr.x * dir, hr.y)
	_hand_radius = float(anim.get("hand_radius", 4.0))

	var blend: float = 1.0 - exp(-18.0 * delta)
	deform_scale = deform_scale.lerp(Vector2(sx, sy), blend)
	deform_rot = lerpf(deform_rot, deg_to_rad(rot_deg), blend)
	deform_lift = lerpf(deform_lift, config.sprite_half_h * (1.0 - deform_scale.y) + y_offset, blend)
	deform_skew = lerpf(deform_skew, deg_to_rad(skew_deg), blend)

	visual.scale = Vector2(config.sprite_base_scale * deform_scale.x, config.sprite_base_scale * deform_scale.y)
	visual.rotation = deform_rot
	visual.skew = deform_skew
	visual.position = Vector2(0.0, deform_lift)
	visual.flip_h = facing_override < 0
	var hand_blend: float = 1.0 - exp(-14.0 * delta)
	_hand_l = _hand_l.lerp(_hand_l_target, hand_blend)
	_hand_r = _hand_r.lerp(_hand_r_target, hand_blend)
	queue_redraw()

#endregion

#region Visibility
func set_sprite_visible(should_show: bool) -> void:
	if visual != null:
		visual.visible = should_show

#endregion

#region Drawing
func _draw() -> void:
	if _hands_visible:
		# Slight backward bias so hand placement indicates facing direction.
		var bias := 3.0 * float(_facing)
		var hand_color := Color(0.25, 0.55, 1.0, 0.95)
		var outline := Color(0.12, 0.25, 0.6, 0.95)
		var l := _hand_l + Vector2(bias, 0.0)
		var r := _hand_r + Vector2(bias, 0.0)
		draw_circle(l, _hand_radius, hand_color)
		draw_circle(l, _hand_radius, outline, false, 1.5)
		draw_circle(r, _hand_radius, hand_color)
		draw_circle(r, _hand_radius, outline, false, 1.5)
	if _show_buried_marker:
		var side: float = 18.0 * _buried_ratio
		var size := Vector2(side, side)
		var top_left := Vector2(-size.x * 0.5, -33.0 - side)
		draw_rect(Rect2(top_left, size), Color(1.0, 0.92, 0.2, 0.95), true)
		draw_rect(Rect2(top_left, size), Color(0.6, 0.45, 0.0, 1.0), false, 2.0)
#endregion
