## Blurs nodes rendered under it based on z-index or position in the scene tree
## Do NOT use for parallax blurs
@tool
class_name BlurLayer
extends Control

## The amount of blur to apply
@export_range(0.0, 8.0) var blur_strength: float = 2.0:
	set(value):
		blur_strength = value
		while not is_instance_valid(_blur_screen):
			return
		if not _blur_screen.is_node_ready():
			await _blur_screen.ready
		_blur_screen.set_instance_shader_parameter("blur_amount", value)

@onready var _blur_screen: ColorRect = $blur_screen
