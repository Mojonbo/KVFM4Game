class_name UnitPath extends TileMapLayer

@export var _grid_to_use : grid = preload("res://02_scene_FIREEMBLEM/tres/test_grid.tres")

var _pathfinder : PathFinder
var current_path := PackedVector2Array()

func initialize( walkable_cells: Array ) -> void:
	_pathfinder = PathFinder.new(_grid_to_use, walkable_cells)

func draw(cell_start: Vector2, cell_end: Vector2) -> void:
	clear()
	current_path = _pathfinder.calculate_point_path(cell_start, cell_end)
	for cell in current_path:
		set_cell(cell)
	set_cells_terrain_connect(current_path, 0, 0)
	if len(current_path) > 0:
		set_cell(current_path[-1], 0, get_cell_atlas_coords(current_path[-1]) + Vector2i(6,0) )

func stop() -> void:
	_pathfinder = null
	clear()
