class_name UnitManager
extends RefCounted

## Mantiene unidades, miniaturas y ocupación del tablero durante el prototipo.

var units: Array[UnitData] = []
var models_by_id: Dictionary = {}
var occupied_cells: Dictionary = {}
var deployment_manager: DeploymentManager
var last_error: String = ""


func _init(new_deployment_manager: DeploymentManager) -> void:
	deployment_manager = new_deployment_manager


func register_unit(unit: UnitData) -> bool:
	if unit == null or unit.unit_id.is_empty() or get_unit(unit.unit_id) != null:
		return false
	units.append(unit)
	return true


func get_unit(unit_id: String) -> UnitData:
	for unit in units:
		if unit.unit_id == unit_id:
			return unit
	return null


func get_available_units() -> Array[UnitData]:
	var result: Array[UnitData] = []
	for unit in units:
		if not unit.is_deployed:
			result.append(unit)
	return result


func get_all_models() -> Array[ModelData]:
	var result: Array[ModelData] = []
	for unit in units:
		for model in unit.models:
			result.append(model)
	return result


func get_model(model_id: String) -> ModelData:
	return models_by_id.get(model_id) as ModelData


func get_model_at(coordinates: Vector2i) -> ModelData:
	return occupied_cells.get(coordinates) as ModelData


func deploy(unit_id: String, anchor: Vector2i, grid: HexGrid) -> bool:
	last_error = ""
	var unit := get_unit(unit_id)
	if unit == null:
		last_error = "No se encontró la unidad seleccionada."
		return false
	var plan := deployment_manager.plan_deployment(unit, anchor, grid, occupied_cells)
	if plan.size() != unit.model_count:
		last_error = deployment_manager.last_error
		return false

	var new_models: Array[ModelData] = []
	for index in range(plan.size()):
		var model_id := "%s_model_%d" % [unit.unit_id, index + 1]
		var model := ModelData.new(model_id, unit.unit_id, plan[index])
		new_models.append(model)
	for model in new_models:
		unit.models.append(model)
		models_by_id[model.model_id] = model
		occupied_cells[model.coordinates] = model
	unit.is_deployed = true
	return true
