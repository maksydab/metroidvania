extends Node

@export var scene:PackedScene;
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	get_tree().change_scene_to_packed(scene)
	#DisplayServer.window_set_size(Vector2i(100,100))


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
