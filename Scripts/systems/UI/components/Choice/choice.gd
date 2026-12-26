extends Label

@export var key:String;
@export var choices_keys:Array[String]
@export var choices_content:Array[String]
@export var translated:bool = false;
@export var is_lang_switch:bool = false;
var cur_index = 0;
var past_index=-1;
var is_selected = false;
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	if key.is_empty():
		return
	var saved_value = Manager.settings.get_setting(key)
	if saved_value != null:
		var saved_index = choices_keys.find(str(saved_value))
		if saved_index != -1:
			cur_index = saved_index

	past_index = -1

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	if is_visible_in_tree():
		if is_selected:
			if Input.is_action_just_pressed("abs_left"):
				cur_index =(cur_index-1+choices_keys.size())%choices_keys.size()
				if get_parent().has_method("play_sfx"):
					get_parent().play_sfx()
			if Input.is_action_just_pressed("abs_right") or Input.is_action_just_pressed("abs_confirm"):
				if get_parent().has_method("play_sfx"):
					get_parent().play_sfx()
				cur_index =(cur_index+1+choices_keys.size())%choices_keys.size()
		if cur_index!=past_index:
			past_index=cur_index;
			if translated:
				text=Manager.translate.get_translation(
					choices_content[cur_index],
					choices_content[cur_index]
				)
			else:
				text=choices_content[cur_index]
			if is_lang_switch:
				Manager.translate.change_lang(choices_keys[cur_index])
			else:
				Manager.settings.set_setting(key,choices_keys[cur_index])
				
func select():
	is_selected=true
func deselect():
	is_selected=false
