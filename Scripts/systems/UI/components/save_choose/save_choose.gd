@tool
extends Selectable

@export var save_slot:int = 0;
func load_save():
	Manager.save.change_slot(save_slot)
	Manager.save.load_data()
	Manager.level.change_level(load(Manager.save.read(["last","room_path"],"res://Scenes/Levels/Jade_veil/big_lake_1.tscn")),Manager.save.read(["last","bench_id"],1))
func _process(delta: float) -> void:
	super._process(delta)
	if is_selected && Input.is_action_just_pressed("abs_confirm") && is_visible_in_tree():
		load_save()
