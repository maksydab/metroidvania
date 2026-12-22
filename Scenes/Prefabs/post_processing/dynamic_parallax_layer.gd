@tool
class_name DynamicParallaxLayer
extends CanvasLayer

## The distance that the parallax layer is from the center plane;
## Larger positive numbers mean farther away, 0 means aligned with the camera view,
## and more negative numbers mean closer to the camera
@export var _distance: float = 0: set = _update_distance
@export_group("Distance Configurations")
@export_range(0.0, 8.0, 0.1) var blur_foreground_amount: float = 0.0:
	set(value):
		blur_foreground_amount = value
		_update_distance_visual()
## User-defined minimum distance value
@export var _distance_min: float = -10:
	set(value):
		_distance_min = value
		_update_distance_visual()
## User-defined maximum distance value
@export var _distance_max: float = 10:
	set(value):
		_distance_max = value
		_update_distance_visual()
## Number to multiplier the [member _distance] with the [member CanvasLayer.layer] by
@export var _layer_offset_multiplier: int = -10
## User-defined minimum parallax scale; values lower than 1 mean the layer moves slower than the camera
@export var _parallax_scale_min: float = 0.5:
	set(value):
		_parallax_scale_min = value
		_update_parallax_scale()
## User-defined maximum parallax scale; values greater than 1 mean the layer moves faster than the camera
@export var _parallax_scale_max: float = 2:
	set(value):
		_parallax_scale_max = value
		_update_parallax_scale()
		
## The foreground distance at which the layer becomes completely black
@export var _foreground_darken_distance_min: float = -1:
	set(value):
		_foreground_darken_distance_min = value
		_blur_group.modulate = lerp(Color.WHITE, Color.BLACK, \
			remap(_distance, 0, _foreground_darken_distance_min, 0, 1))

## The node to parent background elements to so that they are blurred
@onready var _blur_group: CanvasGroup = $blur_group

func _ready() -> void:
	_update_distance(_distance)

func _update_distance(new_distance: float) -> void:
	_distance = clampf(new_distance, _distance_min, _distance_max)
	_update_parallax_scale()
	layer = int(_layer_offset_multiplier * float(new_distance))
	_update_distance_visual()

## Update blur strength (if going into the background) or darkness (if going into the foreground)
func _update_distance_visual() -> void:
	if not is_instance_valid(_blur_group):
		return

	if _distance_min >= _distance_max:
		push_error("_distance_min must be less than _distance_max")
		return

	if _distance > 0:
		_blur_group.set_instance_shader_parameter(
			"blur_amount",
			remap(_distance, 0, _distance_max, 0, 8)
		)
		_blur_group.modulate = Color.WHITE
	else:
		_blur_group.set_instance_shader_parameter(
			"blur_amount",
			blur_foreground_amount
		)
		_blur_group.modulate = lerp(
			Color.WHITE,
			Color.BLACK,
			remap(_distance, 0, _foreground_darken_distance_min, 0, 1)
		)

## Update the rate at which the layer follows the camera
func _update_parallax_scale() -> void:
		follow_viewport_scale = _map_follow_scale(_distance, _parallax_scale_min, _parallax_scale_max)

## Get the canvas scale mapping the [member _distance_min] and [member _distance_max] to a specified minimum and maximum of an exponential range
func _map_follow_scale(value: float, min_scale: float, max_scale: float) -> float:
	if min_scale >= max_scale:
		push_error("min_scale ", min_scale, " must be less than max_scale ", max_scale)
		return 1
	var clamped_value: float = clampf(value, _distance_min, _distance_max)
	var pct = (clamped_value - _distance_min) / (_distance_max - _distance_min)
	var ratio = min_scale / max_scale
	return max_scale * pow(ratio, pct)
