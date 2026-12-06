class_name TileHighlight extends TileMapLayer

func draw(cells: Array) -> void:
	clear()
	for cell in cells:
		set_cell(cell, 0, Vector2i(0,0))
		
func draw_range(cells: Array, type: int) -> void:
	for cell in cells:
		set_cell(cell, 0, Vector2i(0,type))
