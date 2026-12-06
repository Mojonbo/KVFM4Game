extends Microgame

@export var cat_tres: Array[ Boshi ]
var tres_to_use : Boshi

func initialize( difficulty_to_use : int, time_multi : float ) -> void:
	difficulty = difficulty_to_use
	time_allowed *= time_multi
	mg_timer = timer_scene.instantiate()
	mg_timer.initial_time = time_allowed
	mg_timer.outoftime.connect(end_game, CONNECT_ONE_SHOT)
	add_child(mg_timer)
	
	## Microgame-specific setting of nodes based on difficulty parameter goes here
	tres_to_use = cat_tres[ randi_range(0,len(cat_tres)-1) ]
	$TextureRect.texture = load( tres_to_use.image_path )
	
	change_state( STATE.DISABLED )
	await get_tree().create_timer(0.3).timeout # Wait an arbitrary moment before enabling control
	change_state( STATE.CONTROL )

func end_game() -> void:
	## Used for propagating signal from timer
	if tres_to_use.target_rect.has_point($Sprite2D.position):
		succeeded = true
	else:
		$x.position = $Sprite2D.position
		$x.visible = true
		$x.play("default")
	$circle.position = tres_to_use.target_rect.position + tres_to_use.target_rect.size/2
	$circle.visible = true
	$circle.play("default")
	await get_tree().create_timer(0.5).timeout
	microgame_end.emit(succeeded)

func _process(_delta: float) -> void:
	if current_state != STATE.CONTROL:
		return
	for d in Directions.input_to_vector.keys():
		if Input.is_action_pressed(d):
			var new_pos = $Sprite2D.position + (Directions.input_to_vector[d] * 5)
			if new_pos.x >= 0 and new_pos.y >= 0:
				if new_pos.x <= 1200 and new_pos.y <= 630:
					$Sprite2D.position = new_pos

func _input(event: InputEvent) -> void:
	if current_state != STATE.CONTROL:
		return
	else:
		## Microgame-specific input goes here. E.g.;
		pass
