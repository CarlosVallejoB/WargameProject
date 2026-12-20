class_name MovementManager
extends RefCounted

## Conserva destinos provisionales y confirma el movimiento de una unidad de forma atómica.

var grid: HexGrid
var unit_manager: UnitManager
var planned_destinations: Dictionary = {}
var last_error: String = ""


func _init(new_grid: HexGrid, new_unit_manager: UnitManager) -> void:
	grid = new_grid
	unit_manager = new_unit_manager
	for model in unit_manager.get_all_models():
		model.movement_original = model.coordinates


func preview_path(model_id: String, destination: Vector2i) -> Array[Vector2i]:
	last_error = ""
	var model := unit_manager.get_model(model_id)
	if model == null:
		last_error = "No se encontró la miniatura seleccionada."
		return []
	var unit := unit_manager.get_unit(model.owner_unit_id)
	if unit == null or unit.movement_confirmed:
		last_error = "Esta unidad ya confirmó su movimiento."
		return []
	var start := model.movement_original
	var blocked := unit_manager.occupied_cells.duplicate()
	blocked.erase(start)
	for reserved_model_id in planned_destinations:
		if reserved_model_id != model_id:
			blocked[planned_destinations[reserved_model_id]] = true
	var path := HexPathfinder.find_path(grid, start, destination, blocked)
	if path.is_empty():
		last_error = "No hay un camino válido hasta esa casilla."
	elif path.size() - 1 > unit.movement:
		last_error = "El destino supera el MOV disponible (%d)." % unit.movement
		return []
	return path


func plan_move(model_id: String, destination: Vector2i) -> bool:
	var model := unit_manager.get_model(model_id)
	if model == null:
		last_error = "No se encontró la miniatura seleccionada."
		return false
	var unit := unit_manager.get_unit(model.owner_unit_id)
	if unit == null or unit.movement_confirmed:
		last_error = "Esta unidad ya confirmó su movimiento."
		return false
	if destination == model.movement_original:
		planned_destinations.erase(model_id)
		model.movement_status = "pending"
		last_error = ""
		return true
	var path := preview_path(model_id, destination)
	if path.is_empty():
		return false
	planned_destinations[model_id] = destination
	model.movement_status = "planned"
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
	var final_positions: Array[Vector2i] = []
	var unique_destinations: Dictionary = {}
	for model in unit.models:
		var destination: Vector2i = planned_destinations.get(model.model_id, model.movement_original)
		if unique_destinations.has(destination):
			last_error = "Dos miniaturas no pueden terminar en la misma casilla."
			return false
		unique_destinations[destination] = true
		var occupant := unit_manager.get_model_at(destination)
		if occupant != null and occupant.owner_unit_id != unit_id:
			last_error = "Una casilla de destino está ocupada por otra unidad."
			return false
		final_positions.append(destination)
	for model in unit.models:
		unit_manager.occupied_cells.erase(model.coordinates)
	for index in range(unit.models.size()):
		var model := unit.models[index]
		model.coordinates = final_positions[index]
		model.movement_status = "planned" if planned_destinations.has(model.model_id) else "unchanged"
		unit_manager.occupied_cells[model.coordinates] = model
		planned_destinations.erase(model.model_id)
	unit.movement_confirmed = true
	return true
