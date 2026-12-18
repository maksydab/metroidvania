extends Node

@onready var panels = [$main, $choose_save, $settings, $Controller_change, $keyboard_change]

var history: Array = []

func hideall():
	for node in panels:
		node.visible = false

func _ready() -> void:
	hideall()
	$main.visible = true

func _process(delta: float) -> void:
	pass

func goto(node: Node) -> void:
	history.append(get_current())
	hideall()
	node.visible = true

func get_current() -> Node:
	for node in panels:
		if node.visible:
			return node
	return null

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("abs_escape"):
		if history.size() > 0:
			var prev = history.pop_back()
			hideall()
			if prev:
				prev.visible = true
		get_viewport().set_input_as_handled()

func _on_play_pressed() -> void:
	goto($choose_save)

func _on_settings_pressed() -> void:
	goto($settings)

func _on_controller_pressed() -> void:
	goto($Controller_change)

func _on_keyboard_pressed() -> void:
	goto($keyboard_change)
