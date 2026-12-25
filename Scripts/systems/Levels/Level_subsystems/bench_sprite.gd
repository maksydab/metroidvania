extends Sprite2D

@export var scene:String;
@export var bench_id:int=0;
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass

func interact(player:Player):
	print("sat on bench: ",bench_id)
	Manager.save.write(["last","room_path"], scene)
	Manager.save.write(["last","bench_id"], bench_id)
	Manager.save.write_data()
