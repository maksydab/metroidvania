class_name StateMachine
extends Node

var this_node
var default_state: String = ""
var active_children: Array[State] = []
var suspended_branches: Array = []
var current: State = null

func _ready() -> void:
	process_physics_priority = -1
	_setup_all()

func _setup_all() -> void:
	if this_node == null:
		this_node = get_parent()
	for c in get_children():
		if c is State:
			_setup_state(c, null)

func _setup_state(s: State, parent: State) -> void:
	s.this_node = this_node
	s.state_machine = self
	s.parent_state = parent
	for c in s.get_children():
		if c is State:
			_setup_state(c, s)
func add_state(state_name: String, state: State, parent_state: State = null) -> void:
	state.name = state_name
	if parent_state == null:
		if state.get_parent() == null:
			add_child(state)
		_setup_state(state, null)
	else:
		if state.get_parent() == null:
			parent_state.add_child(state)
		_setup_state(state, parent_state)

func start(state_name: String = "") -> void:
	if state_name == "":
		state_name = default_state
	if state_name == "":
		push_warning("StateMachine: no default state")
		return
	_setup_all()
	switch_state(state_name)
func switch_state(state_name: String, from: State = null) -> void:
	var target := _resolve_state(state_name, from if from else current)
	if target == null:
		push_warning("StateMachine: state not found: " + state_name)
		return
	_do_switch(target)

func switch_state_without_kill(state_name: String, from: State = null) -> void:
	var target := _resolve_state(state_name, from if from else current)
	if target == null:
		push_warning("StateMachine: state not found: " + state_name)
		return
	_do_switch_no_kill(target)

func halt_and_switch(state_name: String, from: State = null) -> void:
	var target := _resolve_state(state_name, from if from else current)
	if target == null:
		push_warning("StateMachine: state not found: " + state_name)
		return
	_do_halt_and_switch(target)

func kill_state(s: State) -> void:
	var was_current := (current == s)
	var parent := s.parent_state
	s.exit()
	if parent:
		parent.active_children.erase(s)
		if not parent.parallel and parent.active_children.is_empty():
			kill_state(parent)
	else:
		active_children.erase(s)
		if active_children.is_empty():
			_resume_suspended()
	if was_current:
		current = _find_deepest_active()

func kill_current() -> void:
	if current:
		kill_state(current)

func _do_switch(target: State) -> void:
	var top := _top_level(target)
	for c in active_children.duplicate():
		if c != top:
			c.exit()
			active_children.erase(c)
	if top in active_children:
		_switch_within(top, target)
	else:
		active_children.append(top)
		top.enter_chain_to(target)
	current = target

func _do_switch_no_kill(target: State) -> void:
	var top := _top_level(target)
	if top in active_children:
		_switch_within(top, target)
	else:
		active_children.append(top)
		top.enter_chain_to(target)
	current = target

func _do_halt_and_switch(target: State) -> void:
	for c in active_children.duplicate():
		var deepest := _deepest_active_in(c)
		suspended_branches.append([c, deepest])
		c.exit()
		active_children.erase(c)
	var top := _top_level(target)
	active_children.append(top)
	top.enter_chain_to(target)
	current = target

func _switch_within(state: State, target: State) -> void:
	if state == target:
		return
	var next := _direct_child_on_path(state, target)
	if not state.parallel:
		for c in state.active_children.duplicate():
			if c != next:
				c.exit()
				state.active_children.erase(c)
	if next in state.active_children:
		_switch_within(next, target)
	else:
		state.active_children.append(next)
		next.enter_chain_to(target)

func _resume_suspended() -> void:
	var branches := suspended_branches.duplicate()
	suspended_branches.clear()
	for pair in branches:
		active_children.append(pair[0])
		pair[0].enter_chain_to(pair[1])
		current = pair[1]

func _resolve_state(state_name: String, from: State) -> State:
	if from == null:
		for c in get_children():
			if c is State and c.name == state_name:
				return c
		return _find_first_by_name(self, state_name)
	for c in from.get_children():
		if c is State and c.name == state_name:
			return c
	var s := from
	while s != null:
		var parent := s.parent_state
		var siblings: Array = parent.get_children() if parent else get_children()
		for c in siblings:
			if c is State and c.name == state_name:
				return c
		s = parent
	# global fallback (unique names across tree)
	return _find_first_by_name(self, state_name)

func _find_first_by_name(node: Node, state_name: String) -> State:
	for c in node.get_children():
		if c is State and c.name == state_name:
			return c
		var found := _find_first_by_name(c, state_name)
		if found:
			return found
	return null

func _top_level(s: State) -> State:
	var cur := s
	while cur.parent_state != null:
		cur = cur.parent_state
	return cur

func _deepest_active_in(s: State) -> State:
	if s.active_children.is_empty():
		return s
	return _deepest_active_in(s.active_children[0])

func _find_deepest_active() -> State:
	if active_children.is_empty():
		return null
	return _deepest_active_in(active_children[0])

func _direct_child_on_path(state: State, target: State) -> State:
	if target == state:
		return state
	var s := target
	while s.parent_state != state:
		s = s.parent_state
		if s == null:
			return null
	return s
func _process(dt: float) -> void:
	for c in active_children.duplicate():
		if c in active_children:
			_tick_update(c, dt)

func _physics_process(dt: float) -> void:
	for c in active_children.duplicate():
		if c in active_children:
			_tick_physics(c, dt)

func _tick_update(s: State, dt: float) -> void:
	s.update(dt)
	for c in s.active_children.duplicate():
		if c in s.active_children:
			_tick_update(c, dt)

func _tick_physics(s: State, dt: float) -> void:
	s.physics_update(dt)
	for c in s.active_children.duplicate():
		if c in s.active_children:
			_tick_physics(c, dt)
