class_name State
extends Node

var this_node
var state_machine: StateMachine
var parent_state: State = null

var parallel: bool = false
var default_child: String = ""
var active_children: Array[State] = []
func enter_chain_to(target: State) -> void:
	on_enter()
	if parallel:
		for c in get_children():
			if c is State:
				active_children.append(c)
				if _is_ancestor_of(c, target):
					c.enter_chain_to(target)
				else:
					c.enter_chain_to(c)
	else:
		if target == self:
			var def := _find_default_child()
			if def:
				active_children.append(def)
				def.enter_chain_to(def)
		else:
			var next := _direct_child_on_path(self, target)
			active_children.append(next)
			next.enter_chain_to(target)

func exit() -> void:
	_exit_children()
	on_exit()

func _exit_children() -> void:
	for c in active_children.duplicate():
		c.exit()
	active_children.clear()
func on_enter() -> void: 
	pass
func on_exit()  -> void: 
	pass
func update(_dt: float) -> void: 
	pass
func physics_update(_dt: float) -> void: 
	pass
	
	
	
	
	
	
	
	
	
	
func switch_state(state_name: String) -> void:
	state_machine.switch_state(state_name, self)

func switch_state_without_kill(state_name: String) -> void:
	state_machine.switch_state_without_kill(state_name, self)

func halt_and_switch(state_name: String) -> void:
	state_machine.halt_and_switch(state_name, self)

func kill_current() -> void:
	state_machine.kill_state(self)









func _find_default_child() -> State:
	if default_child != "":
		return get_node_or_null(default_child)
	for c in get_children():
		if c is State:
			return c
	return null

func _direct_child_on_path(state: State, target: State) -> State:
	if target == state:
		return state
	var s := target
	while s.parent_state != state:
		s = s.parent_state
		if s == null:
			push_error("state: target isn't  an descendant")
			return null
	return s

func _is_ancestor_of(a: State, b: State) -> bool:
	var s := b
	while s != null:
		if s == a:
			return true
		s = s.parent_state
	return false
