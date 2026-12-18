
class_name InputSystem
extends Node
const INPUT_GROUP := "gameplay"
var settings_manager: Settings
func _ready() -> void:
	settings_manager = Manager.settings
	if settings_manager == null:
		push_error("input_system: manager.settings is null check manager initialization")
		return
	if not settings_manager.input_bindings_changed.is_connected(_rebuild_input_map):
		settings_manager.input_bindings_changed.connect(_rebuild_input_map)
	_rebuild_input_map()
func _rebuild_input_map() -> void:
	_rebuild_device("keyboard")
	_rebuild_device("controller")

func _rebuild_device(device_type: String) -> void:
	var groups := settings_manager.get_input_groups(device_type)

	for group in groups:
		for action in groups[group]:
			var map_name := _get_map_name(device_type, group, action)
			var input_code: int = int(groups[group][action])

			if InputMap.has_action(map_name):
				InputMap.erase_action(map_name)

			InputMap.add_action(map_name)

			if input_code == -1:
				continue

			var event: InputEvent

			if device_type == "keyboard":
				var key_event := InputEventKey.new()
				key_event.keycode = input_code
				event = key_event
			else:
				var button_event := InputEventJoypadButton.new()
				button_event.button_index = input_code
				button_event.device = -1
				event = button_event

			InputMap.action_add_event(map_name, event)


func _get_map_name(device_type: String, group: String, action: String) -> String:
	return "input_%s_%s_%s" % [device_type, group, action]
func _get_device_actions(action: String, group: String = INPUT_GROUP) -> Array[String]:
	return [
		_get_map_name("keyboard", group, action),
		_get_map_name("controller", group, action)
	]

func is_pressed(action: String, group: String = INPUT_GROUP) -> bool:
	for map_name in _get_device_actions(action, group):
		if Input.is_action_pressed(map_name):
			return true
	return false

func is_just_pressed(action: String, group: String = INPUT_GROUP) -> bool:
	for map_name in _get_device_actions(action, group):
		if Input.is_action_just_pressed(map_name):
			return true
	return false


func is_released(action: String, group: String = INPUT_GROUP) -> bool:
	return not is_pressed(action, group)


func is_just_released(action: String, group: String = INPUT_GROUP) -> bool:
	for map_name in _get_device_actions(action, group):
		if Input.is_action_just_released(map_name):
			return true
	return false

func get_axis(negative_action: String, positive_action: String, group: String = INPUT_GROUP) -> float:
	var negative := is_pressed(negative_action, group)
	var positive := is_pressed(positive_action, group)

	return float(positive) - float(negative)

func get_vector(
	left_action: String = "move_left",
	right_action: String = "move_right",
	up_action: String = "move_up",
	down_action: String = "move_down",
	group: String = INPUT_GROUP
) -> Vector2:
	return Input.get_vector(
		_get_map_name("keyboard", group, left_action),
		_get_map_name("keyboard", group, right_action),
		_get_map_name("keyboard", group, up_action),
		_get_map_name("keyboard", group, down_action)
	) + _get_controller_vector(group)


func _get_controller_vector(group: String) -> Vector2:
	var left := _get_map_name("controller", group, "move_left")
	var right := _get_map_name("controller", group, "move_right")
	var up := _get_map_name("controller", group, "move_up")
	var down := _get_map_name("controller", group, "move_down")

	return Vector2(
		float(Input.is_action_pressed(right)) - float(Input.is_action_pressed(left)),
		float(Input.is_action_pressed(down)) - float(Input.is_action_pressed(up))
	).normalized()


func get_movement(group: String = INPUT_GROUP) -> Vector2:
	var direction := Vector2(
		get_axis("move_left", "move_right", group),
		get_axis("move_up", "move_down", group)
	)
	return direction.normalized()
func set_keyboard_binding(action: String, keycode: int, group: String = INPUT_GROUP) -> void:
	settings_manager.set_keyboard_binding(group, action, keycode)
func set_controller_binding(action: String, button: int, group: String = INPUT_GROUP) -> void:
	settings_manager.set_controller_binding(group, action, button)
func get_keyboard_binding(action: String, group: String = INPUT_GROUP) -> int:
	return settings_manager.get_keyboard_binding(group, action)
func get_controller_binding(action: String, group: String = INPUT_GROUP) -> int:
	return settings_manager.get_controller_binding(group, action)
func get_keyboard_binding_name(action: String, group: String = INPUT_GROUP) -> String:
	return settings_manager.get_keyboard_binding_name(group, action)
func get_controller_binding_name(action: String, group: String = INPUT_GROUP) -> String:
	return settings_manager.get_controller_binding_name(group, action)
