extends Microgame

const speed_mult = 1000
@onready var cursor_node = $CursorNode
@onready var sticker_button_node = $StickerButtonNode
@onready var sticker_menu_node = $StickerMenuNode
@onready var sticker_menu_grid = $StickerMenuNode/GridContainer
const sticker_scene = preload("res://04_scene_DISCORDCAE/sticker.tscn")

func _ready() -> void:
	mg_timer = timer_scene.instantiate()
	mg_timer.initial_time = time_allowed
	mg_timer.outoftime.connect(end_game, CONNECT_ONE_SHOT)
	add_child(mg_timer)
	
	sticker_button_node.visible = false
	sticker_menu_node.visible = false
	_assign_stickers()
	
	change_state( STATE.DISABLED )
	await get_tree().create_timer(0.3).timeout # Wait an arbitrary moment before enabling control
	change_state( STATE.CONTROL )


func _assign_stickers() -> void:
	var array = []
	for i in range(16):
		array.append(i + 1)
	array.shuffle()
	var array2 = array.slice(0, 12)
	# jank way of ensuring cae shows up as a sticker
	while (3 not in array2 and 11 not in array2 and 14 not in array2):
		array.shuffle()
		array2 = array.slice(0, 12)
	for i in array2:
		var sticker = sticker_scene.instantiate()
		var sprite = sticker.get_node_or_null("StickerArea2D/Sprite2D")
		var texture = load("res://04_scene_DISCORDCAE/graphics_2d/stickers/%s.png" % [i])
		sprite.texture = texture
		sticker_menu_grid.add_child(sticker)
		if i in [3, 11, 14]:
			sticker.cae_sticker = true

	_toggle_stickers_detection(false)

func _toggle_stickers_detection(dir = true) -> void:
	var children = sticker_menu_grid.get_children()
	for c in children:
		c.get_node_or_null("StickerArea2D").monitoring = dir
		c.get_node_or_null("StickerArea2D").monitorable = dir

func end_game() -> void:
	## Used for propagating signal from timer
	#if tres_to_use.target_rect.has_point($Cursor.position):
	#else:
		#$x.position = $Cursor.position
		#$x.visible = true
		#$x.play("default")
	##$circle.position = tres_to_use.target_rect.position + tres_to_use.target_rect.size/2
	if succeeded:
		$circle.visible = true
		$circle.play("default")
	else:
		$x.visible = true
		$x.play("default")
	await get_tree().create_timer(0.5).timeout
	microgame_end.emit(succeeded)

func _process(_delta: float) -> void:
	if current_state != STATE.CONTROL:
		return
	_handle_cursor(_delta)
	_handle_input(_delta)
	
func _handle_cursor(_delta):
	var dir_change = Input.get_vector('dir_left','dir_right','dir_up','dir_down')
	cursor_node.position.x = clamp(cursor_node.position.x + (dir_change.x * speed_mult * _delta), 480, 1440)
	cursor_node.position.y = clamp(cursor_node.position.y + (dir_change.y * speed_mult * _delta), 260, 810)

func _handle_input(_delta):
	if cursor_node.sticker_button_state == cursor_node.STICKER_BUTTON_HOVER:
		if Input.is_action_just_pressed("button_select"):
			if sticker_menu_node.visible:
				sticker_menu_node.visible = false
				_toggle_stickers_detection(false)
			else:
				sticker_menu_node.visible = true
				_toggle_stickers_detection(true)
		return
	
	if Input.is_action_just_pressed("button_select"):
		# get sticker pressed
		var areas = cursor_node.get_overlapping_areas()
		if areas:
			var area = areas[0]
			if is_instance_valid(area):
				if area.get_parent().cae_sticker:
					succeeded = true
				end_game()
					
func _input(_event: InputEvent) -> void:
	if current_state != STATE.CONTROL:
		return
	else:
		## Microgame-specific input goes here. E.g.;
		pass
