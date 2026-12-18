extends Node2D

@export var bench_id: int;


func _on_body_entered(body: Node2D) -> void:
	if body:
		if body.is_in_group("player"):
			pass
