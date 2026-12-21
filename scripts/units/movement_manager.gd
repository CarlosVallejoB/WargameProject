class_name MovementManager
extends RefCounted

## Planifica traslaciones rígidas de unidades y confirma tramos sin exceder MOV.

var grid: HexGrid
var unit_manager: UnitManager
var blocked_cells: Dictionary = {}
var movement_spent: Dictionary = {}
var phase_start_positions: Dictionary = {}
var confirmed_paths: Dictionary = {}
var preview_unit_id: String = ""
var preview_positions: Array[Vector2i] = []
var preview_path: Array[Vector2i] = []
var preview_steps: int = 0
var preview_reaches_cursor: bool = false
var last_error: String = ""


func _init(new_grid: HexGrid, new_unit_manager: UnitManager) -> void:
	grid = new_grid
	unit_manager = new_unit_manager
	for unit in unit_manager.units:
		var positions: Array[Vector2i] = []
		for model in unit.models:
			model.movement_original = model.coordinates
			positions.append(model.coordinates)
		phase_start_positions[unit.unit_id] = positions
		movement_spent[unit.unit_id] = 0
		var route: Array[Vector2i] = []
		if not unit.models.is_empty():
			route.append(unit.models[0].coordinates)
		confirmed_paths[unit.unit_id] = route


func get_movement_spent(unit_id: String) -> int:
	return int(movement_spent.get(unit_id, 0))


func get_movement_remaining(unit_id: String) -> int:
	var unit := unit_manager.get_unit(unit_id)
	if unit == null:
		return 0
	return maxi(unit.movement - get_movement_spent(unit_id), 0)


func get_confirmed_path(unit_id: String) -> Array[Vector2i]:
	return _get_confirmed_path(unit_id)


func set_blocked_cells(cells: Dictionary) -> void:
	blocked_cells = cells.duplicate()


func preview_move(unit_id: String, requested_anchor: Vector2i) -> bool:
	last_error = ""
	preview_unit_id = unit_id
	preview_positions.clear()
	preview_path.clear()
	preview_steps = 0
	preview_reaches_cursor = false
	var unit := unit_manager.get_unit(unit_id)
	if unit == null or not unit.is_deployed:
		last_error = "Selecciona una unidad desplegada."
		return false
	for model in unit.models:
		preview_positions.append(model.coordinates)
	for coordinate in _get_confirmed_path(unit_id):
		preview_path.append(coordinate)
	if unit.movement_confirmed:
		last_error = "Esta unidad ya confirmó su movimiento."
		return false
	var remaining := get_movement_remaining(unit_id)
	if unit.models.is_empty():
		last_error = "La unidad no tiene más MOV disponible."
		return false
	var current_anchor := unit.models[0].coordinates
	var relative_positions: Array[Vector2i] = []
	for model in unit.models:
		relative_positions.append(model.coordinates - current_anchor)
	var blocked := blocked_cells.duplicate()
	for coordinate in unit_manager.occupied_cells:
		var occupant := unit_manager.get_model_at(coordinate)
		if occupant != null and occupant.owner_unit_id != unit_id:
			blocked[coordinate] = true
	var route: Array[Vector2i] = [current_anchor]
	if remaining > 0:
		route = HexPathfinder.find_formation_path(grid, current_anchor, requested_anchor, relative_positions, blocked, remaining)
	if route.is_empty():
		last_error = "La formación no cabe de forma válida en esa zona."
		return true
	var final_anchor := route[route.size() - 1]
	var offset := final_anchor - current_anchor
	preview_positions.clear()
	for model in unit.models:
		preview_positions.append(model.coordinates + offset)
	preview_steps = route.size() - 1
	preview_reaches_cursor = final_anchor == requested_anchor
	for index in range(1, route.size()):
		preview_path.append(route[index])
	return true


func apply_partial_move(unit_id: String, requested_anchor: Vector2i) -> bool:
	if not preview_move(unit_id, requested_anchor):
		return false
	if preview_steps <= 0:
		last_error = "No hay un desplazamiento nuevo que confirmar."
		return false
	var unit := unit_manager.get_unit(unit_id)
	if unit == null or preview_positions.size() != unit.models.size():
		last_error = "No se pudo validar la formación completa."
		return false
	var unique_destinations: Dictionary = {}
	for coordinates in preview_positions:
		if unique_destinations.has(coordinates):
			last_error = "La formación produciría miniaturas solapadas."
			return false
		unique_destinations[coordinates] = true
		if blocked_cells.has(coordinates):
			last_error = "Una miniatura de la formación encontraría una casilla bloqueada."
			return false
		var occupant := unit_manager.get_model_at(coordinates)
		if occupant != null and occupant.owner_unit_id != unit_id:
			last_error = "La formación se solaparía con otra unidad."
			return false
	for model in unit.models:
		unit_manager.occupied_cells.erase(model.coordinates)
	for index in range(unit.models.size()):
		var model := unit.models[index]
		model.coordinates = preview_positions[index]
		model.movement_status = "planned"
		unit_manager.occupied_cells[model.coordinates] = model
	movement_spent[unit_id] = get_movement_spent(unit_id) + preview_steps
	confirmed_paths[unit_id] = preview_path.duplicate()
	clear_preview()
	return true


func confirm_unit(unit_id: String) -> bool:
	last_error = ""
	var unit := unit_manager.get_unit(unit_id)
	if unit == null or not unit.is_deployed:
		last_error = "Selecciona una unidad desplegada."
		return false
	if unit.movement_confirmed:
		last_error = "Esta unidad ya confirmó su movimiento."
		return false
	unit.movement_confirmed = true
	for model in unit.models:
		model.movement_status = "planned" if get_movement_spent(unit_id) > 0 else "unchanged"
	if preview_unit_id == unit_id:
		clear_preview()
	return true


func clear_preview() -> void:
	preview_unit_id = ""
	preview_positions.clear()
	preview_path.clear()
	preview_steps = 0
	preview_reaches_cursor = false


func _get_confirmed_path(unit_id: String) -> Array[Vector2i]:
	var result: Array[Vector2i] = []
	var stored: Variant = confirmed_paths.get(unit_id, [])
	for coordinates in stored:
		result.append(coordinates)
	return result
