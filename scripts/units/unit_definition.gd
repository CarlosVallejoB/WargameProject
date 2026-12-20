class_name UnitDefinition
extends RefCounted

## Datos estáticos y configurables de una unidad.

var unit_id: String
var display_name: String
var texture: Texture2D
var model_count: int
var movement: int


func _init(new_unit_id: String, new_display_name: String, new_texture: Texture2D, new_model_count: int, new_movement: int) -> void:
	unit_id = new_unit_id
	display_name = new_display_name
	texture = new_texture
	model_count = new_model_count
	movement = maxi(new_movement, 0)
