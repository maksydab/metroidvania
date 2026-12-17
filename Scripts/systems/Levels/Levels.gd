class_name LevelSystem
extends Node

var player: CharacterBody2D

var current_level: Node2D
var to_door_id: int = 0

const PLAYER = preload("res://Scripts/systems/Player/Player.tscn")

func _ready() -> void:
	player = PLAYER.instantiate()
	add_child(player)
