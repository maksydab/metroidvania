@tool
class_name PlatformerLevelController
extends Node2D

## Loads level data at runtime and builds editor preview blocks.

#region Nodes
@onready var level_root: Node2D = $LevelRoot
@onready var player: Player = $Player
@onready var camera: PlatformerCamera = $Camera
@onready var level_loader: LevelLoader = $LevelLoader
#endregion

#region State
@export var default_level: LevelData:
	set(value):
		default_level = value
		if is_node_ready():
			rebuild_preview()
@export var show_editor_ui_banner: bool = false:
	set(value):
		show_editor_ui_banner = value
		_sync_editor_ui_banner()
var current_level: LevelData
var _ingame_editor: Node = null
#endregion

#region Lifecycle
func _ready() -> void:
	current_level = default_level
	rebuild_preview()
	_setup_ingame_editor()
#endregion

#region Level
func rebuild_preview(reset_player: bool = true) -> void:
	var data := current_level if current_level != null else default_level
	if data == null or level_root == null or level_loader == null:
		return
	if level_loader.has_method("build_level"):
		level_loader.call("build_level", data, level_root)
	else:
		push_warning("LevelLoader.build_level unavailable; reload scripts/project.")
	if camera != null and camera.has_method("set_world_size"):
		camera.call("set_world_size", data.world_size)
	if camera != null and camera.has_method("set_camera_regions"):
		camera.call("set_camera_regions", data.camera_regions)
	if camera != null and camera.has_method("set_camera_limits"):
		camera.call("set_camera_limits", data.camera_limits)
	_sync_backdrop(data.world_size)
	if reset_player and not Engine.is_editor_hint() and player != null:
		player.global_position = data.player_spawn
		player.velocity = Vector2.ZERO

func set_current_level(data: LevelData, reset_player: bool = false) -> void:
	current_level = data
	rebuild_preview(reset_player)

func _sync_backdrop(size: Vector2) -> void:
	var backdrop := get_node_or_null("Backdrop") as ColorRect
	if backdrop != null:
		backdrop.size = size

func _setup_ingame_editor() -> void:
	if Engine.is_editor_hint():
		return
	var editor_script := load("res://platformer/level/level_editor.gd")
	if editor_script == null:
		return
	var editor = editor_script.new()
	editor.name = "LevelEditor"
	add_child(editor)
	_ingame_editor = editor
	_sync_editor_ui_banner()
	if editor.has_method("setup"):
		editor.call("setup", self, current_level if current_level != null else default_level)

func _sync_editor_ui_banner() -> void:
	if _ingame_editor != null:
		_ingame_editor.set("show_ui_banner", show_editor_ui_banner)
#endregion
