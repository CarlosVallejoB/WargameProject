class_name HexBoardView
extends Control

## Dibuja el tablero y convierte la interacción del ratón en coordenadas axiales.

signal cell_hover_changed(coordinates: Vector2i, is_over_cell: bool)
signal cell_selected(coordinates: Vector2i)

const CELL_FILL := Color(0.20, 0.24, 0.29, 0.0)
const CELL_HOVER := Color(0.29, 0.62, 0.82, 0.26)
const CELL_SELECTED := Color(0.95, 0.62, 0.18, 0.42)
const CELL_OUTLINE := Color(0.78, 0.84, 0.88, 0.9)

var grid: HexGrid
var hex_radius: float = 32.0
var visual_gap: float = 2.0
var hovered_cell: Vector2i
var selected_cell: Vector2i
var has_hovered_cell: bool = false
var has_selected_cell: bool = false
var _grid_origin: Vector2 = Vector2.ZERO


func setup(new_grid: HexGrid, new_hex_radius: float, new_visual_gap: float) -> void:
	grid = new_grid
	hex_radius = maxf(new_hex_radius, 4.0)
	visual_gap = clampf(new_visual_gap, 0.0, hex_radius * 0.4)
	_update_grid_origin()
	queue_redraw()


func get_board_center() -> Vector2:
	# El centro del tablero es el centro de sus límites, no el origen axial.
	return size * 0.5


func get_board_pixel_size() -> Vector2:
	if grid == null or grid.cells.is_empty():
		return Vector2.ZERO
	var minimum := Vector2(INF, INF)
	var maximum := Vector2(-INF, -INF)
	for coordinates in grid.cells:
		var point := HexGridLogic.axial_to_pixel(coordinates, hex_radius)
		minimum = minimum.min(point)
		maximum = maximum.max(point)
	var hex_half_width := hex_radius * 0.8660254037844386
	return Vector2(maximum.x - minimum.x + 2.0 * hex_half_width, maximum.y - minimum.y + 2.0 * hex_radius)


func _notification(what: int) -> void:
	if what == NOTIFICATION_RESIZED:
		_update_grid_origin()
		queue_redraw()
		_update_hover(get_local_mouse_position())


func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseMotion:
		_update_hover(event.position)
	elif event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
			_update_hover(event.position)
			if has_hovered_cell:
				selected_cell = hovered_cell
				has_selected_cell = true
				cell_selected.emit(selected_cell)
				queue_redraw()
			accept_event()


func _draw() -> void:
	if grid == null:
		return
	var corners := HexGridLogic.hex_corners(hex_radius - visual_gap)
	for coordinates in grid.cells:
		var center := _grid_origin + HexGridLogic.axial_to_pixel(coordinates, hex_radius)
		var polygon := PackedVector2Array()
		for corner in corners:
			polygon.append(center + corner)
		var fill := CELL_FILL
		if has_selected_cell and coordinates == selected_cell:
			fill = CELL_SELECTED
		elif has_hovered_cell and coordinates == hovered_cell:
			fill = CELL_HOVER
		draw_colored_polygon(polygon, fill)
		var outline := polygon.duplicate()
		outline.append(polygon[0])
		draw_polyline(outline, CELL_OUTLINE, 1.5, true)


func _update_grid_origin() -> void:
	if grid == null or grid.cells.is_empty():
		_grid_origin = size * 0.5
		return
	var minimum := Vector2(INF, INF)
	var maximum := Vector2(-INF, -INF)
	for coordinates in grid.cells:
		var point := HexGridLogic.axial_to_pixel(coordinates, hex_radius)
		minimum = minimum.min(point)
		maximum = maximum.max(point)
	_grid_origin = size * 0.5 - (minimum + maximum) * 0.5


func _update_hover(mouse_position: Vector2) -> void:
	var next_has_hovered := false
	var next_hovered := Vector2i.ZERO
	if grid != null and grid.get_cell_count() > 0:
		next_hovered = HexGridLogic.pixel_to_axial(mouse_position - _grid_origin, hex_radius)
		next_has_hovered = grid.contains(next_hovered)
	if next_has_hovered == has_hovered_cell and (not next_has_hovered or next_hovered == hovered_cell):
		return
	has_hovered_cell = next_has_hovered
	hovered_cell = next_hovered
	cell_hover_changed.emit(hovered_cell, has_hovered_cell)
	queue_redraw()
