class_name PlatformerStateMachine
extends RefCounted

#region State
var player: Player
var current_state: PlatformerState
var current_name: StringName = &""
var previous_name: StringName = &""
var states: Dictionary = {}

#endregion

#region Initialization
func init(p: Player, state_map: Dictionary, initial_name: StringName) -> void:
	player = p
	states = state_map
	current_name = initial_name
	current_state = states.get(initial_name)
	if current_state != null:
		_update_turn_jump_permission(initial_name)
		current_state.enter(player)

#endregion

#region Update
func physics_update(delta: float) -> void:
	if current_state != null:
		current_state.physics_update(player, delta)

#endregion

#region Transitions
func transition_to(new_name: StringName) -> void:
	var new_state: PlatformerState = states.get(new_name)
	if new_state == null or new_state == current_state:
		return
	var old_name: StringName = current_name
	if current_state != null:
		current_state.exit(player)
	current_state = new_state
	current_name = new_name
	previous_name = old_name
	_update_turn_jump_permission(new_name)
	current_state.enter(player)
#endregion

func _update_turn_jump_permission(state_name: StringName) -> void:
	var st: PlatformerState = states.get(state_name)
	if st == null:
		return
	player.can_turn_jump = st is GroundedState and player.high_jump_unlocked
#endregion
