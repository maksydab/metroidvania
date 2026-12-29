extends Control

var player:Player
var last_max:int = -1
@export var front_mask:Texture
@export var back_mask:Texture

func update_health_container():
	var childrener = $health/health_front_cont.get_children()
	if len(childrener)>last_max:
		for x in range(len(childrener)):
			if x>last_max:
				childrener[x].queue_free()
	else:
		for x in range(last_max-len(childrener)):
			var rect1:TextureRect = TextureRect.new()
			rect1.name = "front_mask"
			var parenter:Control = Control.new()
			var rectback:TextureRect = TextureRect.new()
			rectback.name = "back_mask"
			rect1.texture = front_mask
			rect1.expand_mode=TextureRect.EXPAND_FIT_WIDTH_PROPORTIONAL
			rectback.expand_mode=TextureRect.EXPAND_FIT_WIDTH_PROPORTIONAL
			rectback.texture = back_mask
			$health/health_front_cont.add_child(rect1)
			$health/health_back_cont.add_child(rectback)
			
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	#print(get_parent().get_parent())
	player = get_parent().get_parent()
	last_max = player.max_health

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	if last_max!=player.max_health:
		last_max=player.max_health
		update_health_container()
	var front_children = $health/health_front_cont.get_children()
	for x in range(len(front_children)):
		front_children[x].visible = x<player.health
