class_name LevelSystem
extends Node

var player: CharacterBody2D

var current_level: Node2D
var to_door_id: int = 0
const PLAYER = preload("res://Scripts/systems/Player/Player.tscn")
func _ready() -> void:
	player = PLAYER.instantiate()
	add_child(player)

func change_level(new_level: PackedScene,spawn_door_id: int) -> void:
	if spawn_door_id>=0:
		to_door_id = spawn_door_id
		if current_level:
			current_level.queue_free()
		current_level = new_level.instantiate()
		get_tree().root.add_child(current_level)
		var spawn_points = current_level.get_node("Doors")
		for spawn in spawn_points.get_children():
			if spawn.door_id == to_door_id:
				player.global_position = spawn.global_position
				break
	else:
		pass
