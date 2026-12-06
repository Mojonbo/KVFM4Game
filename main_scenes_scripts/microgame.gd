class_name Microgame extends CanvasLayer

"""
Microgames are the main scene that plays during each microgame.
Game_mode selects this scene through its paired resource, loads it, and adds this scene as a child.
Generally, microgames run on a timer (time_allowed).
When the timer runs out, it checks whether the state is ready to quit or not.
If it is, then the signal to return to transition sounds.
If not, it awaits for the END state to send this same signal (animation dependent)
The signal may also fire on a delay if the goal is met exceedingly quickly.
"""

@export var timer_scene := preload("res://main_scenes_scripts/mg_timer.tscn")
@export_range(1,3,1) var difficulty : int
@export var time_allowed : float
var succeeded : bool = false
var mg_timer : MicrogameTimer

signal microgame_end( success : bool ) ## Emits when the timer detonates and the transition screen should start

enum STATE { CONTROL , DISABLED } ## Input and Animations may check for state
var current_state : STATE

func initialize( difficulty_to_use : int, time_multi : float ) -> void:
	difficulty = difficulty_to_use
	time_allowed *= time_multi
	mg_timer = timer_scene.instantiate()
	mg_timer.initial_time = time_allowed
	mg_timer.outoftime.connect(end_game, CONNECT_ONE_SHOT)
	add_child(mg_timer)
	
	## Microgame-specific setting of nodes based on difficulty parameter goes here
	
	change_state( STATE.DISABLED )
	await get_tree().create_timer(0.3).timeout # Wait an arbitrary moment before enabling control
	change_state( STATE.CONTROL )

func end_game() -> void:
	## Used for propagating signal from timer
	await get_tree().create_timer(0.5).timeout
	microgame_end.emit(succeeded)

func change_state( new_state : STATE = STATE.DISABLED ) -> void:
	if current_state == new_state:
		return
	current_state = new_state

func _process(_delta: float) -> void:
	## Microgame-specific process goes here
	pass

func _input(_event: InputEvent) -> void:
	if current_state != STATE.CONTROL:
		return
	else:
		## Microgame-specific input goes here. E.g.;
		#if _event.is_action_just_pressed("Input Map action name"):
		pass
