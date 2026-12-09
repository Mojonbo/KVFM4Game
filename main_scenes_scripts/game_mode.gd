class_name GameMode extends CanvasLayer

"""
Main loads this scene. 
This scene stores game score and # of lives.
It also determines which microgames to load, and is responsible for loading them + the transition screens.
Microgames are loaded from the resources in "microgame_tres_library" folder.
Signals from the transition scene dictate when to load a new microgame.
Signals from the microgame tell when to load a new transition.
"""

@export var transition_scene := preload("res://main_scenes_scripts/game_transition.tscn")
@export var instruction_scene := preload("res://main_scenes_scripts/instructions.tscn")

@export_range(1,3,1) var current_difficulty : int = 1
@export var endless : bool = false ## If true, games loop until the player runs out of lives.
var games_array : Array[ MicrogameLoader ]
var current_index : int ## index of the games_array = 0
var current_transition : GameTransition
var current_mg : Microgame
var next_mg : Microgame
var lives : int = 4
var score : int = 20

func _ready() -> void:
	## Reads the directory "microgame_tres_library" and constructs an array of all microgames available.
	## The array is then shuffled so that games play in a random order.
	var dir := DirAccess.open("res://main_scenes_scripts/microgame_tres_library/")
	if dir == null:
		printerr("Could not open resources folder")
		return
	#dir.list_dir_begin()
	for file in dir.get_files():
		var resource : MicrogameLoader = ResourceLoader.load(str("res://main_scenes_scripts/microgame_tres_library/",file))
		#Optionally: check category tags
		if resource.unlocked:
			games_array.append(resource)
	if len(games_array) == 0:
		printerr("No microgame resources found")
		return
	games_array.shuffle()
	
	## Load GameTransition for the first time
	add_gametransition( true, true )

func add_gametransition( success : bool, first : bool = false ) -> void:
	## First, load microgame in advance since this may take a fraction of a second
	load_microgame()
	## Then, instantiate the pre-loaded transition scene and let it begin animating
	current_transition = transition_scene.instantiate()
	add_child(current_transition)
	if first:
		current_transition.initialize(lives, score, "NEUTRAL")
	elif success:
		current_transition.initialize(lives, score, "WIN")
	else:
		current_transition.initialize(lives, score, "LOSE")
	current_transition.begin_microgame.connect( add_microgame, CONNECT_ONE_SHOT )
	if !first:
		current_transition.stop_microgame.connect( end_microgame, CONNECT_ONE_SHOT )

func load_microgame() -> void:
	## Access the microgame from the array at current index and load it.
	## By loading in advance, any load times for microgames won't stutter the game.
	var new_mg_path = games_array[current_index].microgame_dir_path
	if new_mg_path == null: ## the MicrogameLoader tres returns null when path is not valid
		return
	next_mg = load(new_mg_path).instantiate()

func add_microgame() -> void:
	## Adds the microgame to tree after the transition signals its ready.
	current_mg = next_mg
	current_mg.difficulty = current_difficulty
	add_child(current_mg)
	current_mg.microgame_end.connect(add_gametransition, CONNECT_ONE_SHOT)
	## Add instructional text. This frees itself after a second.
	var new_instructions = instruction_scene.instantiate()
	add_child(new_instructions)
	new_instructions.instruct(games_array[current_index].instruction_text)

func end_microgame() -> void:
	## Unload the current microgame and move the index up to the next game and begin loading it
	if endless:
		current_index = wrapi( current_index + 1, 0, len(games_array) )
	else:
		current_index += 1
	if !is_instance_valid(current_mg):
		return
	elif current_mg.is_inside_tree():
		current_mg.queue_free()
	if current_index < len(games_array):
		load_microgame()
	else:
		## TODO reached the end of the finite games array. This is the win condition in non-endless mode
		printerr("Reached end of games array without an exit function")
