class_name Interactable
extends Area2D

@export var text: Label
@export var anim: Array[Texture2D]
@export var text_contents: String = "Rest"
@export var frame_duration: float = 0.03
@export var text_fade_duration: float = 0.1
@onready var icon: Sprite2D = $Icon

var selected: bool = false
var player: Node2D = null
var animation_tween: Tween
var text_tween: Tween

func _ready() -> void:
	text.text = text_contents

	text.modulate.a = 0.0
	text.visible = false

	icon.visible = false
	if anim.size() > 0:
		icon.texture = anim[0]
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)


func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		selected = true
		player = body

		show_prompt()


func _on_body_exited(body: Node2D) -> void:
	if body == player:
		selected = false
		player = null

		hide_prompt()


func show_prompt() -> void:
	if animation_tween:
		animation_tween.kill()

	if text_tween:
		text_tween.kill()

	if anim.is_empty():
		return
	icon.visible = true
	text.visible = true
	animation_tween = create_tween()
	for frame in range(anim.size()):
		animation_tween.tween_callback(
			func():
				icon.texture = anim[frame]
		)

		if frame < anim.size() - 1:
			animation_tween.tween_interval(frame_duration)
	text_tween = create_tween()
	text_tween.tween_property(
		text,
		"modulate:a",
		1.0,
		text_fade_duration
	).from(0.0)


func hide_prompt() -> void:
	if animation_tween:
		animation_tween.kill()

	if text_tween:
		text_tween.kill()

	if anim.is_empty():
		text.visible = false
		icon.visible = false
		return
	animation_tween = create_tween()
	for frame in range(anim.size() - 1, -1, -1):
		animation_tween.tween_callback(
			func():
				icon.texture = anim[frame]
		)
		if frame > 0:
			animation_tween.tween_interval(frame_duration)
	text_tween = create_tween()
	text_tween.tween_property(
		text,
		"modulate:a",
		0.0,
		text_fade_duration
	)
	animation_tween.tween_callback(
		func():
			if not selected:
				icon.visible = false
				text.visible = false
	)

func _process(delta: float) -> void:
	if Manager.inputs.is_just_pressed("interact"):
		if selected and is_instance_valid(player):
			for child in get_children():
				if child.has_method("interact"):
					child.interact(player)
