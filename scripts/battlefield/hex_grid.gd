class_name HexGrid
extends RefCounted

## Almacena las casillas de una distribución rectangular expresada en axial.

var columns: int = 0
var rows: int = 0
var cells: Array[Vector2i] = []
var _cell_lookup: Dictionary = {}


func generate(new_columns: int, new_rows: int) -> void:
	columns = maxi(new_columns, 0)
	rows = maxi(new_rows, 0)
	cells.clear()
	_cell_lookup.clear()
	for row in range(rows):
		for column in range(columns):
			var coordinates := HexGridLogic.offset_to_axial(column, row)
			cells.append(coordinates)
			_cell_lookup[coordinates] = true


func contains(coordinates: Vector2i) -> bool:
	return _cell_lookup.has(coordinates)


func get_cell_count() -> int:
	return cells.size()
