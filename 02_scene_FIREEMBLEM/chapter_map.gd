extends Microgame

func receive_success_signal( triangle : int ) -> void:
	if triangle == 1:
		succeeded = true

func _ready() -> void:
	initialize(1,1.0)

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
	await get_tree().create_timer(0.3).timeout
	microgame_end.emit(succeeded)

func change_state( new_state : STATE = STATE.DISABLED ) -> void:
	if current_state == new_state:
		return
	current_state = new_state

func _process(_delta: float) -> void:
	## Microgame-specific process goes here
	pass

func _input(event: InputEvent) -> void:
	if current_state != STATE.CONTROL:
		get_viewport().set_input_as_handled()
		return
	else:
		## Microgame-specific input goes here. E.g.;
		#if _event.is_action_just_pressed("Input Map action name"):
		pass
