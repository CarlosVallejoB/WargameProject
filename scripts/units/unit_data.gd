class_name UnitData
extends RefCounted

## Definición temporal de una unidad para validar el despliegue.

var unit_id: String
var display_name: String
var texture: Texture2D
var model_count: int
var models: Array[ModelData] = []
var is_deployed: bool = false


func _init(new_unit_id: String, new_display_name: String, new_texture: Texture2D, new_model_count: int) -> void:
	unit_id = new_unit_id
	display_name = new_display_name
	texture = new_texture
	model_count = new_model_count
