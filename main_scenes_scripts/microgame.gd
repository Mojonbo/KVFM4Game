class_name Microgame extends CanvasLayer

"""
Microgames are a class of scene that each individual microgame is built on.
Game_mode selects this scene through its paired resource, loads it, and adds this scene as a child.
Generally, microgames run on a timer which is visualized as a child scene of the microgame.
When the timer runs out, it continually checks the "rdy_to_exit" variable to see if the microgame is ready to quit or not.
Once the game is ready to end, it signals "microgame_end" to game_mode, which handles freeing the microgame from memory.
The end signal may also fire on a delay if the goal is met exceedingly quickly.
"""

@export var timer_scene := preload("res://main_scenes_scripts/mg_timer.tscn")
@export_range(1,3,1) var difficulty : int ## Different levels of difficulty may change how the microgame functions
@export var time_allowed : int = 5 ## Timer's time in seconds. This is set by the MicrogameLoader resource.

var mg_timer : MicrogameTimer ## Placeholder pointer to the timer scene

var succeeded : bool = false ## This variable is reported once to the game_mode scene via signal
var rdy_to_exit : bool = true ## The timer will wait to detonate until this bool is true, in case animations need to resolve

signal microgame_end( success : bool ) ## Emits when the timer detonates and the transition screen should start

enum STATE { CONTROL , DISABLED } ## Input and Animations may check for state
var current_state : STATE

func ready() -> void:
	mg_timer = timer_scene.instantiate()
	mg_timer.initial_time = time_allowed
	mg_timer.outoftime.connect(end_game, CONNECT_ONE_SHOT)
	add_child(mg_timer)
	
	## Scene-specific setting of nodes go here
	
	## By default, wait a short period of time before player input is allowed
	## This is meant to allow the microgame to be visible for a second during the transition before it actually begins
	change_state( STATE.DISABLED )
	await get_tree().create_timer(0.3).timeout
	change_state( STATE.CONTROL )

func end_game() -> void:
	## This function propagates the end signal from the timer up to the game_mode scene
	await get_tree().create_timer(0.5).timeout
	microgame_end.emit(succeeded)

func change_state( new_state : STATE = STATE.DISABLED ) -> void:
	if current_state == new_state:
		return
	current_state = new_state

func _process(_delta: float) -> void:
	## Microgame-specific process goes here
	pass

func _unhandled_input(_event: InputEvent) -> void:
	if current_state != STATE.CONTROL:
		return
	else:
		## Microgame-specific input goes here. E.g.;
		#if _event.is_action_just_pressed("InputMap action name"):
			#do_thing
			#get_viewport().set_input_as_handled()
		pass
