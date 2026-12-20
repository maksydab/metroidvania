extends Label

const AXIS_BINDING_OFFSET := 100

@export var action: String = "move_up"
@export var group: String = "gameplay"
@export var device_type: String = "keyboard"
@export var display_name: String = "up"
@export var joystick_deadzone: float = 0.6
@export var controller_device: int = 0

var is_selected := false
var is_listening := false
var _listen_armed := false

func _ready() -> void:
	update_label()

func select() -> void:
	is_selected = true

func deselect() -> void:
	is_selected = false

func start_listening() -> void:
	is_listening = true
	_listen_armed = false
	get_tree().call_group("abs", "set_input_enabled", false)
	update_label()

func stop_listening() -> void:
	is_listening = false
	_listen_armed = false
	get_tree().call_group("abs", "set_input_enabled", true)
	update_label()

func update_label() -> void:
	if not is_node_ready():
		return
	if is_listening:
		text = display_name + ": ..."
	elif device_type == "keyboard":
		text = display_name + ": " + Manager.inputs.get_keyboard_binding_name(action, group)
	elif device_type == "controller":
		var binding := Manager.inputs.get_controller_binding(action, group)
		text = display_name + ": " + format_controller_binding(binding)

func format_controller_binding(idx: int) -> String:
	if idx == -1:
		return "unbound"
	if idx >= AXIS_BINDING_OFFSET:
		return _format_axis_binding(idx)
	var layout := _get_controller_layout(controller_device)
	return _format_button(idx, layout)

func _format_button(idx: int, layout: String) -> String:
	match layout:
		"playstation":
			match idx:
				JOY_BUTTON_A: return "✕"
				JOY_BUTTON_B: return "○"
				JOY_BUTTON_X: return "□"
				JOY_BUTTON_Y: return "△"
				JOY_BUTTON_BACK: return "Share"
				JOY_BUTTON_GUIDE: return "PS"
				JOY_BUTTON_START: return "Options"
				JOY_BUTTON_LEFT_STICK: return "L3"
				JOY_BUTTON_RIGHT_STICK: return "R3"
				JOY_BUTTON_LEFT_SHOULDER: return "L1"
				JOY_BUTTON_RIGHT_SHOULDER: return "R1"
				JOY_BUTTON_DPAD_UP: return "↑"
				JOY_BUTTON_DPAD_DOWN: return "↓"
				JOY_BUTTON_DPAD_LEFT: return "←"
				JOY_BUTTON_DPAD_RIGHT: return "→"
				JOY_BUTTON_MISC1: return "Share"
		"xbox":
			match idx:
				JOY_BUTTON_A: return "A"
				JOY_BUTTON_B: return "B"
				JOY_BUTTON_X: return "X"
				JOY_BUTTON_Y: return "Y"
				JOY_BUTTON_BACK: return "View"
				JOY_BUTTON_GUIDE: return "Guide"
				JOY_BUTTON_START: return "Menu"
				JOY_BUTTON_LEFT_STICK: return "LS"
				JOY_BUTTON_RIGHT_STICK: return "RS"
				JOY_BUTTON_LEFT_SHOULDER: return "LB"
				JOY_BUTTON_RIGHT_SHOULDER: return "RB"
				JOY_BUTTON_DPAD_UP: return "↑"
				JOY_BUTTON_DPAD_DOWN: return "↓"
				JOY_BUTTON_DPAD_LEFT: return "←"
				JOY_BUTTON_DPAD_RIGHT: return "→"
				JOY_BUTTON_MISC1: return "Share"
		_:
			match idx:
				JOY_BUTTON_A: return "A/✕"
				JOY_BUTTON_B: return "B/○"
				JOY_BUTTON_X: return "X/□"
				JOY_BUTTON_Y: return "Y/△"
				JOY_BUTTON_BACK: return "Back/Share"
				JOY_BUTTON_GUIDE: return "Guide"
				JOY_BUTTON_START: return "Start/Options"
				JOY_BUTTON_LEFT_STICK: return "L3"
				JOY_BUTTON_RIGHT_STICK: return "R3"
				JOY_BUTTON_LEFT_SHOULDER: return "L1/LB"
				JOY_BUTTON_RIGHT_SHOULDER: return "R1/RB"
				JOY_BUTTON_DPAD_UP: return "↑"
				JOY_BUTTON_DPAD_DOWN: return "↓"
				JOY_BUTTON_DPAD_LEFT: return "←"
				JOY_BUTTON_DPAD_RIGHT: return "→"
				JOY_BUTTON_MISC1: return "Share"
	return "button %d" % idx

func _format_axis_binding(encoded: int) -> String:
	var offset := encoded - AXIS_BINDING_OFFSET
	var axis := offset / 2
	var dir := offset % 2
	match axis:
		JOY_AXIS_LEFT_X: return "L←" if dir == 0 else "L→"
		JOY_AXIS_LEFT_Y: return "L↑" if dir == 0 else "L↓"
		JOY_AXIS_RIGHT_X: return "R←" if dir == 0 else "R→"
		JOY_AXIS_RIGHT_Y: return "R↑" if dir == 0 else "R↓"
		JOY_AXIS_TRIGGER_LEFT: return "LT"
		JOY_AXIS_TRIGGER_RIGHT: return "RT"
	return "axis %d %s" % [axis, "+" if dir else "-"]

func _get_controller_layout(device: int) -> String:
	if not Input.get_connected_joypads().has(device):
		return "generic"
	var info := Input.get_joy_info(device)
	if not info.is_empty():
		var vendor := int(info.get("vendor_id", 0))
		match vendor:
			0x054C: return "playstation"
			0x045E: return "xbox"
			0x057E: return "nintendo"
		var nm := String(info.get("name", "")).to_lower()
		if "xbox" in nm:
			return "xbox"
		if "ps" in nm or "dualsense" in nm or "dualshock" in nm or "playstation" in nm:
			return "playstation"
		if "nintendo" in nm or "switch" in nm:
			return "nintendo"
	return "generic"

func _process(_delta: float) -> void:
	if is_listening and not _listen_armed and not Input.is_action_pressed("abs_confirm") and is_visible_in_tree():
		_listen_armed = true
	if not is_visible_in_tree():
		_listen_armed = false
		is_listening=false

func _input(event: InputEvent) -> void:
	if is_listening:
		get_viewport().set_input_as_handled()
		if _listen_armed:
			capture_input(event)
		return
	if is_selected and event.is_action_pressed("abs_confirm") and is_visible_in_tree():
		get_viewport().set_input_as_handled()
		start_listening()

func capture_input(event: InputEvent) -> void:
	if device_type == "keyboard":
		if event is InputEventKey and event.pressed and not event.echo:
			Manager.inputs.set_keyboard_binding(action, event.keycode, group)
			stop_listening()
	elif device_type == "controller":
		if event is InputEventJoypadButton and event.pressed:
			Manager.inputs.set_controller_binding(action, event.button_index, group)
			stop_listening()
		elif event is InputEventJoypadMotion:
			if abs(event.axis_value) >= joystick_deadzone:
				var encoded := encode_axis_binding(event.axis, event.axis_value)
				Manager.inputs.set_controller_binding(action, encoded, group)
				stop_listening()
func encode_axis_binding(axis: int, value: float) -> int:
	var dir := 0 if value < 0.0 else 1
	return AXIS_BINDING_OFFSET + axis * 2 + dir
