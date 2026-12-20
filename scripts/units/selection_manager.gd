class_name SelectionManager
extends RefCounted

## Guarda únicamente la unidad seleccionada; la interfaz refleja este estado.

var selected_unit_id: String = ""


func select_model(model_id: String, unit_manager: UnitManager) -> bool:
	var model := unit_manager.get_model(model_id)
	if model == null or not model.is_active:
		return false
	return select_unit(model.owner_unit_id, unit_manager)


func select_unit(unit_id: String, unit_manager: UnitManager) -> bool:
	var unit := unit_manager.get_unit(unit_id)
	if unit == null or not unit.is_deployed:
		return false
	selected_unit_id = unit_id
	return true


func clear() -> void:
	selected_unit_id = ""
