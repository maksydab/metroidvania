extends Node

@onready var panels = [$main, $choose_save, $settings, $Controller_change, $keyboard_change,$Game]
var parent_map: Dictionary = {}
var current: Node = null

func _ready() -> void:
	parent_map = {
		$main: null,
		$choose_save: $main,
		$settings: $main,
		$Controller_change: $settings,
		$keyboard_change: $settings,
		$Game:$settings
	}
	hideall()
	goto($main)

func hideall() -> void:
	for node in panels:
		node.visible = false

func goto(node: Node) -> void:
	hideall()
	current = node
	if node:
		node.visible = true

func goto_deferred(node: Node) -> void:
	call_deferred("goto", node)

func goto_parent() -> void:
	if current == null:
		return
	var parent = parent_map.get(current, null)
	if parent:
		goto_deferred(parent)

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("abs_escape"):
		goto_parent()
		get_viewport().set_input_as_handled()

func _on_play_pressed() -> void:
	print("PLAY pressed")
	goto_deferred($choose_save)
	get_viewport().set_input_as_handled()

func _on_settings_pressed() -> void:
	print("SETTINGS pressed")
	goto_deferred($settings)
	get_viewport().set_input_as_handled()

func _on_controller_pressed() -> void:
	goto_deferred($Controller_change)
	get_viewport().set_input_as_handled()

func _on_keyboard_pressed() -> void:
	goto_deferred($keyboard_change)
	get_viewport().set_input_as_handled()


func _on_game_pressed() -> void:
	goto_deferred($Game)
	get_viewport().set_input_as_handled()
