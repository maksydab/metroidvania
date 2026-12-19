class_name Player
extends CharacterBody2D

@export var stats: PlayerStats

var input_system: InputSystem
var state_machine: StateMachine

func _ready() -> void:
	await get_tree().process_frame
	input_system = Manager.inputs
	if input_system == null:
		push_error("player: inputsystem not found" )

	if stats == null:
		stats = PlayerStats.new()
		push_warning("player: no playerstats resource assigned  using defaults.")

	_setup_states()

func _setup_states() -> void:
	state_machine = StateMachine.new()
	add_child(state_machine)

	var base := BaseState.new()
	base.parallel = true
	state_machine.add_state("Base", base)
	state_machine.add_state("Fall", PlayerFall.new(), base)
	state_machine.add_state("Jump", PlayerJump.new(), base)

	state_machine.start("Base")

func _physics_process(_delta: float) -> void:
	move_and_slide()
func force_state(state_name: String) -> void:
	if state_machine: state_machine.switch_state(state_name)

func force_state_concurrent(state_name: String) -> void:
	if state_machine: state_machine.switch_state_without_kill(state_name)

func force_state_halting(state_name: String) -> void:
	if state_machine: state_machine.halt_and_switch(state_name)

func kill_current_state() -> void:
	if state_machine: state_machine.kill_current()
