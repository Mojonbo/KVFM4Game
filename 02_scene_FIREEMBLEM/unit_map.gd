@tool
class_name unit_map extends Path2D

@export var grid_to_use : grid = preload("res://02_scene_FIREEMBLEM/tres/test_grid.tres") #TODO this will just be the parent later

@export var ally: bool = true :
	set(_a):
		ally = _a
		$PathFollow2D/AnimatedSprite2D.flip_h = !ally
		if ally:
			$PathFollow2D/AnimatedSprite2D.material.set_shader_parameter("palette_row", 0)
		else:
			$PathFollow2D/AnimatedSprite2D.material.set_shader_parameter("palette_row", 1)

@export var class_tres : ClassInfo :
	set(new_class_tres):
		class_tres = new_class_tres
		move_range = class_tres.move_range
		$PathFollow2D/AnimatedSprite2D.sprite_frames = class_tres.map_sprite_tres
		$PathFollow2D/AnimatedSprite2D.play("idle")

@export var unit_name : String = "filler"
@export var max_HP : int = 30
@export var HP : int = 30
@export var inventory : Array[ Itemtres ]

var current_cell := Vector2.ZERO
var prev_pos := Vector2.ZERO

var move_range := 0
var move_speed := 200.0

signal move_finished
signal move_started

## States
@onready var is_selected := false
@onready var is_moving := false
@onready var expired := false

@onready var _path_follow: PathFollow2D = $PathFollow2D
@onready var _sprite: AnimatedSprite2D = $PathFollow2D/AnimatedSprite2D

@onready var _cursor: cursor = $"../../Cursor"

func _ready() -> void:
	if Engine.is_editor_hint():
		return
	set_anim("idle")
	if ally:
		_sprite.material.set_shader_parameter("palette_row", 0)
	else:
		_sprite.material.set_shader_parameter("palette_row", 1)
	move_finished.connect( _cursor.set_active )
	move_started.connect( _cursor.set_inactive )
	## Snap to cell
	self.current_cell = grid_to_use.calculate_grid_coordinates(self.position)
	self.position = grid_to_use.calculate_map_position(current_cell)
	if not Engine.is_editor_hint():
		curve = Curve2D.new()

func _process(delta: float) -> void:
	if is_moving:
		_animate_move()
		_path_follow.progress += move_speed * delta
		if _path_follow.progress_ratio >= 1.0:
			self.is_moving = false
			_path_follow.progress = 0.0
			position = grid_to_use.calculate_map_position(current_cell)
			curve.clear_points()
			move_finished.emit()
		
func move_along(path: PackedVector2Array) -> void:
	move_started.emit()
	if len(path) == 0:
		return
	#curve.add_point(Vector2.ZERO) #Causes zero length bug
	for point in path:
		curve.add_point(grid_to_use.calculate_map_position(point) - position)
	current_cell = path[-1]
	self.is_moving = true

func set_cell(value: Vector2) -> void:
	current_cell = grid_to_use.clamp_to_grid(value)

func get_range() -> Array[int]:
	#var empty_array := []
	#for i in inventory:
	#	for ii in i.range:
	#		if ii not in empty_array:
	#			empty_array.append(ii)
	return [1] ## placeholder

func set_anim(anim_name: String) -> void:
	_sprite.flip_h = !ally
	_sprite.play(anim_name)

func reset_anim() -> void:
	_sprite.flip_h = !ally
	_sprite.play("idle")

func set_sprite( col: String ) -> void:
	match col:
		"blue":
			_sprite.material.set_shader_parameter("palette_row", 0)
		"red":
			_sprite.material.set_shader_parameter("palette_row", 1)
		"green":
			_sprite.material.set_shader_parameter("palette_row", 2)
		_:
			_sprite.material.set_shader_parameter("palette_row", 3)
			
func _animate_move() -> void:
	if prev_pos == _path_follow.position:
		return
	else:
		var direction = _path_follow.position - prev_pos
		direction = direction.normalized()
		prev_pos = _path_follow.position
		
		_sprite.flip_h = !ally
		match direction:
			Vector2.UP:
				_sprite.play("move_up")
			Vector2.DOWN:
				_sprite.play("move_down")
			Vector2.LEFT:
				_sprite.play("move_left")
			_:
				_sprite.flip_h = ally
				_sprite.play("move_left")
