class_name GameBoard extends Node2D

const DIRECTIONS = [Vector2.LEFT, Vector2.RIGHT, Vector2.UP, Vector2.DOWN]

@export var battle_scene := preload("res://02_scene_FIREEMBLEM/battle.tscn")
@export var menu_scene := preload("res://02_scene_FIREEMBLEM/menu.tscn")
@export var forecast_scene := preload("res://02_scene_FIREEMBLEM/combatforecast.tscn")

@export var grid_to_use: grid = preload("res://02_scene_FIREEMBLEM/tres/test_grid.tres")

@onready var _tile_highlights: TileHighlight = $tile_highlights
@onready var _unit_path: UnitPath = $UnitPath
@onready var _cursor: cursor = $"../Cursor"

signal un_highlight
signal jump_to_cell( cell : Vector2 )
signal cursor_inactivate
signal cursor_activate

var _units := {}
var _active_unit: unit_map
var _walkable_cells := []
var _targetable_cells := []

var PLACEHOLDER_TARGET : unit_map

var action_menu : itemmenu
var weapon_menu : itemmenu
var forecast_menu : ForecastMenu

func _ready() -> void:
	_reinitialize()
	
func is_occupied(cell:Vector2) -> bool:
	return true if _units.has(cell) else false

func _activate_cursor() -> void:
	cursor_activate.emit()

func _reinitialize() -> void:
	_units.clear()
	
	for child in get_children():
		var unit := child as unit_map
		if not unit:
			continue
		_units[unit.current_cell] = unit
		if unit.ally:
			jump_to_cell.emit(unit.current_cell)

func get_walkable_cells(unit: unit_map) -> Array:
	return _flood_fill(unit.current_cell, unit.move_range)
	
func get_targetable_cells(unit: unit_map, walkable_cells: Array) -> Array:
	var ranges = unit.get_range()
	
	var array := []
	var stack := walkable_cells.duplicate()
	while len(stack) > 0:
		var current = stack.pop_back()
		for r in ranges:
			for direction in DIRECTIONS:
				var coordinates: Vector2 = (current + (direction*r))
				if coordinates in array || coordinates in walkable_cells:
					continue
				elif !grid_to_use.is_within_bounds(coordinates):
					continue
				array.append(coordinates)
	
	return array
	
func _flood_fill(cell: Vector2, max_distance: int) -> Array:
	var array := []
	var stack := [cell]
	while len(stack) > 0:
		var current = stack.pop_back()
		if not grid_to_use.is_within_bounds(current):
			continue
		if current in array:
			continue
		var difference: Vector2 = (current - cell).abs()
		var distance := int(difference.x + difference.y)
		if distance > max_distance:
			continue
		array.append(current)
		for direction in DIRECTIONS:
			var coordinates: Vector2 = current + direction
			if is_occupied(coordinates):
				continue
			if coordinates in array:
				continue
			stack.append(coordinates)
	return array

func _select_unit(cell: Vector2) -> void:
	if not _units.has(cell):
		return
	_active_unit = _units[cell]
	if !_active_unit.ally || _active_unit.expired:
		return
	_active_unit.is_selected = true
	_walkable_cells = get_walkable_cells(_active_unit)
	_targetable_cells = get_targetable_cells(_active_unit, _walkable_cells)
	_tile_highlights.draw(_walkable_cells)
	_tile_highlights.draw_range(_targetable_cells, 1)
	_unit_path.initialize(_walkable_cells)
	
func _deselect_active_unit() -> void:
	_active_unit.is_selected = false
	_tile_highlights.clear()
	_unit_path.stop()
	
func _clear_active_unit() -> void:
	_active_unit.reset_anim()
	_active_unit = null
	_walkable_cells.clear()

func _move_active_unit(new_cell: Vector2) -> void:
	if is_occupied(new_cell) or not new_cell in _walkable_cells:
		return
	_units.erase(_active_unit.current_cell)
	_units[new_cell] = _active_unit
	_deselect_active_unit()
	_active_unit.move_along(_unit_path.current_path)
	await _active_unit.move_finished
	_check_actions(new_cell)
	#_clear_active_unit()

func _check_actions(cell: Vector2) -> void:
	action_menu = menu_scene.instantiate()
	if len(_active_unit.inventory) > 0:
		for dir in Directions.input_to_vector.values():
			if _units.has(cell + dir):
				if !_units[cell + dir].ally:
					PLACEHOLDER_TARGET = _units[cell + dir]
					action_menu.initialize( 0 , true )
					add_child(action_menu)
					action_menu.attack_choose.connect(_make_attack_menu)
					action_menu.cancel.connect(_deselect_active_unit)
					action_menu.wait.connect(_end_active_unit_turn)
					cursor_inactivate.emit()
					return
	action_menu.initialize( 0 , false )
	add_child(action_menu)
	action_menu.attack_choose.connect(_make_attack_menu, CONNECT_ONE_SHOT)
	action_menu.cancel.connect(_deselect_active_unit, CONNECT_ONE_SHOT)
	action_menu.cancel.connect(_activate_cursor, CONNECT_ONE_SHOT)
	action_menu.wait.connect(_end_active_unit_turn, CONNECT_ONE_SHOT)
	cursor_inactivate.emit()
	return

func _make_attack_menu() -> void:
	weapon_menu = menu_scene.instantiate()
	weapon_menu.initialize( 1, true, _active_unit.inventory, _active_unit.class_tres.usable_weapons )
	weapon_menu.attack_item.connect(_make_combat_forecast, CONNECT_ONE_SHOT)
	weapon_menu.cancel.connect(_check_actions, CONNECT_ONE_SHOT)
	add_child(weapon_menu)

func _make_combat_forecast( atk_item: Itemtres, defender : unit_map = PLACEHOLDER_TARGET) -> void:
	## By default chooses the first direction in the array with a target.
	## Switching between targets edits the current menu via signal, rather than re-instantiating it completely.
	forecast_menu = forecast_scene.instantiate()
	forecast_menu.ally_name = _active_unit.unit_name
	forecast_menu.ally_HP = _active_unit.HP
	forecast_menu.ally_wep = atk_item #_active_unit.inventory[0]
	_active_unit.inventory.erase(atk_item)
	_active_unit.inventory.push_front(atk_item)
	forecast_menu.enemy_name = defender.unit_name
	forecast_menu.enemy_HP = defender.HP
	forecast_menu.enemy_wep = defender.inventory[0]
	forecast_menu.begin_battle.connect(_make_battle_anim, CONNECT_ONE_SHOT)
	forecast_menu.begin_battle.connect( $"../../..".receive_success_signal, CONNECT_ONE_SHOT ) ## inputting the menu is where success is signaled
	add_child(forecast_menu)

func _make_battle_anim( _doesntmatter : int ) -> void:
	var new_battle = battle_scene.instantiate()
	new_battle.ally_info = _active_unit
	new_battle.enemy_info = PLACEHOLDER_TARGET
	add_child(new_battle)
	$"../../..".rdy_to_exit = false
	new_battle.finished.connect($"../../..".receive_animation_signal)
	pass

func _end_active_unit_turn() -> void:
	_active_unit.is_selected = false
	_active_unit.expired = true
	_active_unit.set_sprite("grey")
	_active_unit.reset_anim()

func _on_cursor_accept_pressed(cell: Vector2) -> void:
	if not _active_unit:
		_select_unit(cell)
	elif _active_unit.is_selected:
		_move_active_unit(cell)

func _on_cursor_moved(new_cell: Vector2) -> void:
	un_highlight.emit()
	if new_cell in _units:
		if _units[new_cell].ally and !_units[new_cell].expired:
			_units[new_cell].set_anim("highlight")
			self.un_highlight.connect(_units[new_cell].reset_anim, CONNECT_ONE_SHOT)
			_cursor.set_anim("unit_select")
	else:
		_cursor.set_anim("idle")
	
	if _active_unit and _active_unit.is_selected:
		if new_cell in _walkable_cells:
			_unit_path.draw(_active_unit.current_cell, new_cell)

func _unhandled_input(event: InputEvent) -> void:
	if _active_unit and event.is_action_pressed("button_back"):
		_deselect_active_unit()
		_clear_active_unit()
