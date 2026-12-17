extends Node

@onready var panels = [$main,$choose_save,$settings]
# Called when the node enters the scene tree for the first time.
func hideall():
	for node in panels:
		node.visible=false
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass


func _on_play_pressed() -> void:
	hideall()
	$choose_save.visible=true
