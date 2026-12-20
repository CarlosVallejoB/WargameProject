class_name ModelData
extends RefCounted

## Estado mínimo e independiente de una miniatura individual.

var model_id: String
var owner_unit_id: String
var coordinates: Vector2i
var is_active: bool = true
var movement_original: Vector2i
var movement_status: String = "pending"


func _init(new_model_id: String, new_owner_unit_id: String, new_coordinates: Vector2i) -> void:
	model_id = new_model_id
	owner_unit_id = new_owner_unit_id
	coordinates = new_coordinates
	movement_original = new_coordinates
