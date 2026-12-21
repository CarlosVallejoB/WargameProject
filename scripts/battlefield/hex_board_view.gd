class_name HexBoardView
extends Control

## Dibuja el tablero y convierte la interacción del ratón en coordenadas axiales.

signal cell_hover_changed(coordinates: Vector2i, is_over_cell: bool)
signal cell_selected(coordinates: Vector2i)
signal model_selected(model_id: String)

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
var preview_cells: Array[Vector2i] = []
var preview_is_valid: bool = false
var model_manager: UnitManager
var selected_unit_id: String = ""
var _token_views: Dictionary = {}
var path_preview: Array[Vector2i] = []
var path_preview_valid: bool = false
var formation_preview_positions: Dictionary = {}
var formation_preview_unit_id: String = ""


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
				var clicked_model := model_manager.get_model_at(hovered_cell) if model_manager != null else null
				if clicked_model != null:
					model_selected.emit(clicked_model.model_id)
					accept_event()
					return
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
	for coordinates in preview_cells:
		if not grid.contains(coordinates):
			continue
		var center := _grid_origin + HexGridLogic.axial_to_pixel(coordinates, hex_radius)
		var polygon := PackedVector2Array()
		for corner in corners:
			polygon.append(center + corner)
		draw_colored_polygon(polygon, Color(0.2, 0.85, 0.35, 0.35) if preview_is_valid else Color(0.9, 0.2, 0.18, 0.4))
	_draw_path_preview()


func set_deployment_preview(cells: Array[Vector2i], is_valid: bool) -> void:
	preview_cells = cells.duplicate()
	preview_is_valid = is_valid
	queue_redraw()


func refresh_models(manager: UnitManager, highlighted_unit_id: String = "") -> void:
	model_manager = manager
	selected_unit_id = highlighted_unit_id
	for child in get_children():
		if child is ModelTokenView:
			remove_child(child)
			child.queue_free()
	_token_views.clear()
	if manager == null:
		return
	for model in manager.get_all_models():
		var unit := manager.get_unit(model.owner_unit_id)
		if unit == null:
			continue
		var token := ModelTokenView.new()
		add_child(token)
		token.setup(model, unit.texture, hex_radius * 0.66, highlighted_unit_id == model.owner_unit_id)
		var visual_coordinates: Vector2i = formation_preview_positions.get(model.model_id, model.coordinates)
		token.position = _grid_origin + HexGridLogic.axial_to_pixel(visual_coordinates, hex_radius)
		_token_views[model.model_id] = token


func set_formation_preview(unit_id: String, positions: Array[Vector2i], path: Array[Vector2i], is_valid: bool) -> void:
	formation_preview_unit_id = unit_id
	formation_preview_positions.clear()
	if model_manager != null:
		for model in model_manager.get_all_models():
			var token: ModelTokenView = _token_views.get(model.model_id)
			if token != null:
				token.position = _grid_origin + HexGridLogic.axial_to_pixel(model.coordinates, hex_radius)
		var unit := model_manager.get_unit(unit_id)
		if unit != null and unit.models.size() == positions.size():
			for index in range(unit.models.size()):
				formation_preview_positions[unit.models[index].model_id] = positions[index]
				var token: ModelTokenView = _token_views.get(unit.models[index].model_id)
				if token != null:
					token.position = _grid_origin + HexGridLogic.axial_to_pixel(positions[index], hex_radius)
	preview_cells = positions.duplicate()
	preview_is_valid = is_valid
	path_preview = path.duplicate()
	path_preview_valid = is_valid
	queue_redraw()


func set_path_preview(path: Array[Vector2i], is_valid: bool) -> void:
	path_preview = path.duplicate()
	path_preview_valid = is_valid
	queue_redraw()


func _draw_path_preview() -> void:
	if path_preview.size() < 2:
		return
	var points := PackedVector2Array()
	for coordinates in path_preview:
		points.append(_grid_origin + HexGridLogic.axial_to_pixel(coordinates, hex_radius))
	var path_color := Color(0.35, 1.0, 0.52, 0.9) if path_preview_valid else Color(1.0, 0.28, 0.2, 0.9)
	for index in range(points.size() - 1):
		var start := points[index]
		var finish := points[index + 1]
		var segment := finish - start
		var length := segment.length()
		var direction := segment / maxf(length, 0.001)
		var dash_start := 0.0
		while dash_start < length:
			var dash_end := minf(dash_start + 9.0, length)
			draw_line(start + direction * dash_start, start + direction * dash_end, path_color, 3.0, true)
			dash_start += 15.0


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
