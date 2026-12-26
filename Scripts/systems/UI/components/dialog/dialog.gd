extends Node
@export var dialogs_keys:Array[String];
@export var dialogs:Array[String];
@onready var content = $ColorRect/contents
var cur_dialog = 0
var destiny_text=""
var cur_index = 0;
var time_since_place = 0;
func set_text():
	if Manager.translate.lang == "arabic":
		content.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	destiny_text=Manager.translate.get_translation(dialogs_keys[cur_dialog],dialogs[cur_dialog])
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	set_text()


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	time_since_place+=delta;
	content.text = destiny_text.left(cur_index)
	if time_since_place > 2/(len(destiny_text)+0.01):
		cur_index+=1;
	if Manager.inputs.is_just_pressed("interact") or Manager.inputs.is_just_pressed("move_up"):
		if cur_dialog < len(dialogs)-1:
			cur_dialog += 1
			cur_index = 0
			set_text()
		else:
			queue_free()
			Manager.level.player.unlock_input()
