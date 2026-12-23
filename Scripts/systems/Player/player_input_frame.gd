class_name PlayerInputFrame
extends RefCounted

## Snapshot of player input for one physics frame.

#region Fields
var axis: float = 0.0
var jump_pressed: bool = false
var jump_released: bool = false
var run_pressed: bool = false
var down_held: bool = false
var dir_pressed: int = 0
#endregion

#region Initialization
func _init(p_axis: float = 0.0, p_jump_pressed: bool = false, p_jump_released: bool = false, p_run_pressed: bool = false, p_down_held: bool = false, p_dir_pressed: int = 0) -> void:
	axis = p_axis
	jump_pressed = p_jump_pressed
	jump_released = p_jump_released
	run_pressed = p_run_pressed
	down_held = p_down_held
	dir_pressed = p_dir_pressed
#endregion
