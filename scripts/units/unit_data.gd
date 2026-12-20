class_name UnitData
extends RefCounted

## Estado de una unidad en la partida; los datos estáticos viven en UnitDefinition.

var definition: UnitDefinition
var unit_id: String:
	get:
		return definition.unit_id
var display_name: String:
	get:
		return definition.display_name
var texture: Texture2D:
	get:
		return definition.texture
var model_count: int:
	get:
		return definition.model_count
var movement: int:
	get:
		return definition.movement
var models: Array[ModelData] = []
var is_deployed: bool = false
var movement_confirmed: bool = false


func _init(new_definition: UnitDefinition) -> void:
	definition = new_definition
