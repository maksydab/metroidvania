@tool
extends Selectable

@export var save_slot:int = 0;
func load_save():
	Manager.save.change_slot(save_slot)
	Manager.save.load_data()
	Manager.level.change_level(Manager.save.read(["last","room_path"],"uid://b1lhxib3rnss7"),-1)
