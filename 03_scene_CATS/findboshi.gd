extends Microgame

@export var cat_tres: Array[ Boshi ]
@export var shell_scene : PackedScene = preload("res://03_scene_CATS/shell.tscn")
var tres_to_use : Boshi
var destination_rect : Rect2

func _ready() -> void:
	#if !tres_to_use.is_inside_tree():
	#	printerr("Could not find Boshi game resource")
	#	return
	
	mg_timer = timer_scene.instantiate()
	mg_timer.initial_time = time_allowed
	mg_timer.outoftime.connect(end_game, CONNECT_ONE_SHOT)
	add_child(mg_timer)
	
	## Microgame-specific setting of nodes based on difficulty parameter goes here
	tres_to_use = cat_tres[ randi_range(0,len(cat_tres)-1) ]
	change_state( STATE.DISABLED )
	$Sprite2D/darkness.visible = tres_to_use.dark
	if !tres_to_use.cups:
		$TextureRect.texture = load( tres_to_use.image_path )
		await get_tree().create_timer(0.3).timeout # Wait an arbitrary moment before enabling control
		change_state( STATE.CONTROL )
		destination_rect = tres_to_use.target_rect
	else:
		$Sprite2D.visible = false
		var new_shell = shell_scene.instantiate()
		new_shell.input_enable.connect(change_state, CONNECT_ONE_SHOT)
		new_shell.input_enable.connect(show_cursor, CONNECT_ONE_SHOT)
		mg_timer.outoftime.connect(new_shell.play_reveal, CONNECT_ONE_SHOT)
		add_child(new_shell)

func end_game() -> void:
	## Used for propagating signal from timer
	if destination_rect.has_point($Sprite2D.position):
		succeeded = true
	#else:
	#	$x.position = $Sprite2D.position
	#	$x.visible = true
	#	$x.play("default")
	$circle.position = destination_rect.position + destination_rect.size/2
	$circle.visible = true
	$circle.play("default")
	var tween = get_tree().create_tween()
	if succeeded:
		tween.tween_property($BG, "color", Color.HOT_PINK, 0.2)
	else:
		tween.tween_property($BG, "color", Color.DARK_BLUE, 0.2)
	await get_tree().create_timer(0.5).timeout
	microgame_end.emit(succeeded)

func _process(_delta: float) -> void:
	if current_state != STATE.CONTROL:
		return
	for d in Directions.input_to_vector.keys():
		if Input.is_action_pressed(d):
			var new_pos = $Sprite2D.position + (Directions.input_to_vector[d] * 10)
			if new_pos.x >= 0 and new_pos.y >= 0:
				if new_pos.x <= get_viewport().size.x and new_pos.y <= get_viewport().size.y:
					$Sprite2D.position = new_pos

func _input(_event: InputEvent) -> void:
	if current_state != STATE.CONTROL:
		return
	else:
		## Microgame-specific input goes here. E.g.;
		pass

func show_cursor(_i) -> void:
	$Sprite2D.visible = true
