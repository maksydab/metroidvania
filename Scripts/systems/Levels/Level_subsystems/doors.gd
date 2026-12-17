extends Area2D

@export var door_id: int
@export var destination_level: PackedScene
@export var destination_door_id: int

func _on_body_entered(body: Node2D) -> void:
	if body == Manager.level.player:
		Manager.level.change_level(destination_level,destination_door_id)
