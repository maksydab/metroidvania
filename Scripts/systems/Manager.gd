
extends Node

var save: SaveSystem
var level: LevelSystem
var inputs: InputSystem
var settings: Settings
var translate: TranslationSystem
func _ready() -> void:
	settings = Settings.new()
	settings.name = "Settings"
	add_child(settings)
	save = SaveSystem.new()
	save.name = "SaveSystem"
	add_child(save)
	level = LevelSystem.new()
	level.name = "LevelSystem"
	add_child(level)
	inputs = InputSystem.new()
	inputs.name = "InputSystem"
	add_child(inputs)
	translate = TranslationSystem.new()
	translate.name = "TranslationSystem"
	add_child(translate)
