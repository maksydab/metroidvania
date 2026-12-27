
extends Node

@export var scene: PackedScene
@export var fade_duration: float = 2.0
@export var gradient: Gradient
@onready var texture_rect: TextureRect = $TextureRect
var fade_progress: float = 0.0
func _ready() -> void:
	texture_rect.modulate = Color.TRANSPARENT
func _process(delta: float) -> void:
	fade_progress = minf(fade_progress + delta / fade_duration, 1.0)
	var current_color: Color = gradient.sample(fade_progress)
	texture_rect.modulate = current_color
	if fade_progress >= 1.0:
		get_tree().change_scene_to_packed(scene)
