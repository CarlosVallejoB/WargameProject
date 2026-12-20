class_name ModelTokenView
extends Node2D

## Presenta una miniatura circular sin almacenar reglas de unidad.

var sprite: Sprite2D

var model_id: String = ""
var owner_unit_id: String = ""
var coordinates: Vector2i
var token_radius: float = 20.0
var is_selected: bool = false


func _init() -> void:
	sprite = Sprite2D.new()
	sprite.name = "Sprite2D"
	add_child(sprite)


func setup(model: ModelData, texture: Texture2D, new_radius: float, selected: bool) -> void:
	if model == null or texture == null:
		push_error("No se puede crear una ficha sin datos de miniatura e imagen.")
		return
	model_id = model.model_id
	owner_unit_id = model.owner_unit_id
	coordinates = model.coordinates
	token_radius = new_radius
	is_selected = selected
	sprite.texture = texture
	var circular_material := ShaderMaterial.new()
	circular_material.shader = load("res://shaders/circular_image.gdshader")
	sprite.material = circular_material
	var texture_side := maxf(texture.get_size().x, texture.get_size().y)
	var image_diameter := maxf(token_radius * 2.0 - 8.0, 1.0)
	sprite.scale = Vector2.ONE * (image_diameter / maxf(texture_side, 1.0))
	queue_redraw()


func set_selected(selected: bool) -> void:
	is_selected = selected
	queue_redraw()


func _draw() -> void:
	var border_color := Color(0.84, 0.88, 0.91, 0.95)
	if is_selected:
		border_color = Color(1.0, 0.68, 0.18, 1.0)
		draw_arc(Vector2.ZERO, token_radius - 1.0, 0.0, TAU, 48, border_color, 4.0, true)
		draw_arc(Vector2.ZERO, token_radius - 5.0, 0.0, TAU, 48, border_color.darkened(0.18), 1.5, true)
	else:
		draw_arc(Vector2.ZERO, token_radius - 1.0, 0.0, TAU, 48, border_color, 2.5, true)
