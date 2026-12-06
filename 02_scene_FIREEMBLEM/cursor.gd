class_name cursor extends Node2D

signal accept_pressed(Vector2)
signal moved(Vector2)

@export var grid_to_use: grid = preload("res://02_scene_FIREEMBLEM/tres/test_grid.tres")

var current_cell := Vector2.ZERO
var can_move : bool = true

func _ready() -> void:
	$AnimatedSprite2D.play("idle")
	self.position = grid_to_use.calculate_map_position(current_cell) #Should be the Lord character position

func set_anim(anim_name: String) -> void:
	$AnimatedSprite2D.play(anim_name)
	
func set_active() -> void:
	can_move = true
	self.visible = true
	
func set_inactive() -> void:
	can_move = false
	self.visible = false

func _unhandled_input(event: InputEvent) -> void:
	if !can_move:
		return
	for dir in Directions.input_to_vector.keys():
		if event.is_action_pressed(dir, true):
			var new_cell = current_cell + Directions.input_to_vector[dir]
			if grid_to_use.is_within_bounds(new_cell):
				var tween = get_tree().create_tween()
				can_move = false
				get_viewport().set_input_as_handled()
				if event.is_echo():
					tween.tween_property(self,
									"position",
									grid_to_use.calculate_map_position( new_cell ),
									0.02
									)
				else:
					tween.tween_property(self,
								"position",
								grid_to_use.calculate_map_position( new_cell ),
								0.04
								)
				await tween.finished
				current_cell = new_cell
				moved.emit(current_cell)
				can_move = true
				return
	if event.is_action_pressed("button_select"):
		accept_pressed.emit(current_cell)
		get_viewport().set_input_as_handled()

func _on_game_board_jump_to_cell(new_cell: Vector2) -> void:
	current_cell = new_cell
	moved.emit(current_cell)
	can_move = true
	$AnimatedSprite2D.play("idle")
	self.position = grid_to_use.calculate_map_position(current_cell)
