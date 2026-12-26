@tool
class_name Selectable
extends Control

@export var p_row: int = 0
@export var p_col: int = 0
@export var row: int = 0
@export var column: int = 0
@export var numrows: int = 3
@export var numcols: int = 1
@export var focused: bool = false
@export var select_frames: Array[Texture2D]
@export var deselect_frames: Array[Texture2D]
@export var frame_speed := 0.03

var timer := 0.0
var current_frame := 0
var is_selected := false
var mouse_active := false

var input_cooldown := 0.15
var input_timer := 0.0

func play_sfx():
	$sfx.play()
func select():
	if is_selected:
		return

	is_selected = true
	current_frame = 0
	timer = 0.0
	if select_frames.size() > 0:
		$left.texture = select_frames[0]
		$right.texture = select_frames[0]

	$sfx.play()

	for child in get_children():
		if child.is_in_group("Selectable"):
			if child.has_method("select"):
				child.select()


func deselect():
	if not is_selected:
		return
	is_selected = false
	current_frame = 0
	timer = 0.0
	if deselect_frames.size() > 0:
		$left.texture = deselect_frames[0]
		$right.texture = deselect_frames[0]
	for child in get_children():
		if child.is_in_group("Selectable"):
			if child.has_method("deselect"):
				child.deselect()





func _unhandled_input(event: InputEvent) -> void:
	if not is_visible_in_tree():
		return
	if event is InputEventKey or event is InputEventJoypadButton or event is InputEventJoypadMotion:
		if event.is_pressed():
			mouse_active = false

	if input_timer > 0.0:
		return

	if mouse_active:
		return

	var old_row = p_row
	var old_col = p_col

	if Input.is_action_just_pressed("abs_down"):
		p_row += 1

		if p_row >= numrows:
			p_row = 0
			p_col = (p_col + 1) % numcols

	elif Input.is_action_just_pressed("abs_up"):
		p_row -= 1

		if p_row < 0:
			p_row = numrows - 1
			p_col = (p_col - 1 + numcols) % numcols

	elif Input.is_action_just_pressed("abs_left"):
		p_col -= 1

		if p_col < 0:
			p_col = numcols - 1

	elif Input.is_action_just_pressed("abs_right"):
		p_col += 1

		if p_col >= numcols:
			p_col = 0
	if old_row == p_row and old_col == p_col:
		return

	input_timer = input_cooldown

	update_selection()


func update_selection():
	var should_be_selected = (p_row == row and p_col == column)
	if should_be_selected and not is_selected:
		select()

	elif not should_be_selected and is_selected:
		deselect()


func _input(event: InputEvent) -> void:
	if not is_visible_in_tree():
		return

	if event is InputEventMouseMotion:
		var inside = get_global_rect().has_point(event.global_position)

		if inside:
			if not mouse_active:
				mouse_active = true

			if not is_selected:
				select()

		elif mouse_active and is_selected:
			deselect()


func _process(delta: float) -> void:
	if input_timer > 0.0:
		input_timer = maxf(0.0, input_timer - delta)

	var frames = select_frames if is_selected else deselect_frames
	if frames.is_empty():
		return

	if current_frame >= frames.size() - 1:
		return
	if not is_visible_in_tree():
		deselect()
	timer += delta
	if timer >= frame_speed:
		timer -= frame_speed
		current_frame += 1
		$left.texture = frames[current_frame]
		$right.texture = frames[current_frame]
