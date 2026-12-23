class_name Settings
extends Node

signal input_bindings_changed

const SETTINGS_PATH := "user://settings.json"

const DEFAULT_SETTINGS := {
	"audio": {
		"master_volume": 1.0,
		"music_volume": 0.8,
		"sfx_volume": 1.0
	},
	"input": {
		"keyboard": {
			"gameplay": {
				"move_up": KEY_W,
				"move_down": KEY_S,
				"move_left": KEY_A,
				"move_right": KEY_D,
				"jump": KEY_SPACE,
				"sprint": KEY_SHIFT,
				"interact": KEY_E,
				"confirm": KEY_ENTER,
				"escape": KEY_ESCAPE,
				"beam_skill": KEY_Q,
			}
		},
		"controller": {
			"gameplay": {
				"move_up": JOY_BUTTON_DPAD_UP,
				"move_down": JOY_BUTTON_DPAD_DOWN,
				"move_left": JOY_BUTTON_DPAD_LEFT,
				"move_right": JOY_BUTTON_DPAD_RIGHT,
				"jump": JOY_BUTTON_X,
				"sprint": JOY_BUTTON_RIGHT_SHOULDER,
				"interact": JOY_BUTTON_X,
				"confirm": JOY_BUTTON_A,
				"escape": JOY_BUTTON_START,
				"beam_skill": JOY_BUTTON_Y,
			}
		}
	}
}

var settings: Dictionary = {}


func _ready() -> void:
	load_settings()


func load_settings() -> void:
	if not FileAccess.file_exists(SETTINGS_PATH):
		settings = DEFAULT_SETTINGS.duplicate(true)
		save_settings()
		return

	var file := FileAccess.open(SETTINGS_PATH, FileAccess.READ)

	if file == null:
		push_error("settings: could not open settings file")
		settings = DEFAULT_SETTINGS.duplicate(true)
		return

	var json := JSON.new()
	var error := json.parse(file.get_as_text())
	file.close()

	if error != OK or not json.data is Dictionary:
		push_error("settings: invalid jsonrestoring defaults")
		settings = DEFAULT_SETTINGS.duplicate(true)
		save_settings()
		return

	settings = json.data
	_merge_defaults(settings, DEFAULT_SETTINGS)
	save_settings()


func save_settings() -> void:
	var file := FileAccess.open(SETTINGS_PATH, FileAccess.WRITE)

	if file == null:
		push_error("settings: could not write settings file")
		return

	file.store_string(JSON.stringify(settings, "\t"))
	file.close()


func _merge_defaults(target: Dictionary, defaults: Dictionary) -> void:
	for key in defaults:
		if not target.has(key):
			target[key] = defaults[key].duplicate(true) if defaults[key] is Dictionary else defaults[key]
		elif target[key] is Dictionary and defaults[key] is Dictionary:
			_merge_defaults(target[key], defaults[key])


func set_setting(key: String, value: Variant) -> void:
	settings[key] = value
	save_settings()


func get_setting(key: String, default_value: Variant = null) -> Variant:
	return settings.get(key, default_value)


func delete_setting(key: String) -> void:
	if settings.has(key):
		settings.erase(key)
		save_settings()


func has_setting(key: String) -> bool:
	return settings.has(key)


func set_nested_setting(path: Array, value: Variant) -> void:
	if path.is_empty():
		return

	var current: Dictionary = settings

	for i in range(path.size() - 1):
		var key: Variant = path[i]

		if not current.has(key) or not current[key] is Dictionary:
			current[key] = {}

		current = current[key]

	current[path[-1]] = value
	save_settings()

func get_nested_setting(path: Array, default_value: Variant = null) -> Variant:
	var current: Variant = settings

	for key in path:
		if not current is Dictionary or not current.has(key):
			return default_value

		current = current[key]

	return current


func set_master_volume(value: float) -> void:
	set_nested_setting(["audio", "master_volume"], clampf(value, 0.0, 1.0))


func get_master_volume() -> float:
	return float(get_nested_setting(["audio", "master_volume"], 1.0))


func set_music_volume(value: float) -> void:
	set_nested_setting(["audio", "music_volume"], clampf(value, 0.0, 1.0))


func get_music_volume() -> float:
	return float(get_nested_setting(["audio", "music_volume"], 0.8))


func set_sfx_volume(value: float) -> void:
	set_nested_setting(["audio", "sfx_volume"], clampf(value, 0.0, 1.0))


func get_sfx_volume() -> float:
	return float(get_nested_setting(["audio", "sfx_volume"], 1.0))


func set_input_binding(
	device_type: String,
	group: String,
	action: String,
	input_code: int
) -> void:
	if device_type not in ["keyboard", "controller"]:
		push_error("settings: invalid input device.")
		return

	set_nested_setting(
		["input", device_type, group, action],
		input_code
	)

	input_bindings_changed.emit()


func get_input_binding(
	device_type: String,
	group: String,
	action: String,
	default_value: int = -1
) -> int:
	return int(get_nested_setting(
		["input", device_type, group, action],
		default_value
	))


func get_input_group(device_type: String, group: String) -> Dictionary:
	var result: Variant = get_nested_setting(
		["input", device_type, group],
		{}
	)

	return result.duplicate(true)


func get_input_groups(device_type: String) -> Dictionary:
	var result: Variant = get_nested_setting(
		["input", device_type],
		{}
	)

	return result.duplicate(true)


func get_action_bindings(device_type: String, action: String) -> Dictionary:
	var result := {}
	var groups := get_input_groups(device_type)

	for group in groups:
		if groups[group].has(action):
			result[group] = groups[group][action]

	return result


func has_input_binding(
	device_type: String,
	group: String,
	action: String
) -> bool:
	return get_input_binding(device_type, group, action) != -1


func remove_input_binding(
	device_type: String,
	group: String,
	action: String
) -> void:
	var group_data: Variant = get_nested_setting(
		["input", device_type, group],
		null
	)

	if group_data is Dictionary and group_data.has(action):
		group_data.erase(action)
		save_settings()
		input_bindings_changed.emit()


func reset_input_group(device_type: String, group: String) -> void:
	var defaults: Dictionary = DEFAULT_SETTINGS["input"].get(device_type, {})

	if defaults.has(group):
		set_nested_setting(
			["input", device_type, group],
			defaults[group].duplicate(true)
		)
		input_bindings_changed.emit()


func reset_all_inputs() -> void:
	set_nested_setting(
		["input"],
		DEFAULT_SETTINGS["input"].duplicate(true)
	)
	input_bindings_changed.emit()


func set_keyboard_binding(group: String, action: String, keycode: int) -> void:
	set_input_binding("keyboard", group, action, keycode)


func get_keyboard_binding(group: String, action: String) -> int:
	return get_input_binding("keyboard", group, action)


func set_controller_binding(group: String, action: String, button: int) -> void:
	set_input_binding("controller", group, action, button)


func get_controller_binding(group: String, action: String) -> int:
	return get_input_binding("controller", group, action)


func get_keyboard_binding_name(group: String, action: String) -> String:
	var key := get_keyboard_binding(group, action)

	if key == -1:
		return "unbound"

	return OS.get_keycode_string(key)

func get_controller_binding_name(group: String, action: String) -> String:
	var button := get_controller_binding(group, action)
	if button == -1:
		return "unbound"
	return "button " + str(button)
func reset_all_settings() -> void:
	settings = DEFAULT_SETTINGS.duplicate(true)
	save_settings()
	input_bindings_changed.emit()
