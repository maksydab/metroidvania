extends Area2D

@export var door_id: int
@export var destination_level: String
@export var destination_door_id: int

func _on_body_entered(body: Node2D) -> void:
	print("door entered by:",body,destination_level)
	if body.is_in_group("player"):
		
		Manager.level.change_level(load(destination_level),destination_door_id)
