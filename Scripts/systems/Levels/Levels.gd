class_name LevelSystem
extends Node

var player: CharacterBody2D
var current_level: Node2D
var to_door_id: int = 0
const PLAYER = preload("res://Scripts/systems/Player/Player.tscn")

func change_level(new_level: PackedScene, spawn_door_id: int) -> void:
	if spawn_door_id >= 0:
		print("change level: ",new_level,spawn_door_id)
		to_door_id = spawn_door_id

		if current_level:
			current_level.queue_free()

		get_tree().change_scene_to_packed(new_level)
		await get_tree().process_frame
		if not is_instance_valid(player):
			player = PLAYER.instantiate()
			add_child(player)
		await get_tree().process_frame
		print("tree: ",get_tree().current_scene)
		var spawn_points = get_tree().current_scene.get_node("Doors")
		for spawn in spawn_points.get_children():
			if spawn.door_id == to_door_id:
				player.global_position = spawn.global_position
				break
	else:
		to_door_id = spawn_door_id

		if current_level:
			current_level.queue_free()

		get_tree().change_scene_to_packed(new_level)
		await get_tree().process_frame
		if not is_instance_valid(player):
			player = PLAYER.instantiate()
			add_child(player)

		var spawn_points = get_tree().current_scene.get_node("Benches")
		for spawn in spawn_points.get_children():
			for child in spawn.get_children():
				if child.has_method("interact"):
					if child.bench_id == to_door_id:
						player.global_position = child.global_position
						break
