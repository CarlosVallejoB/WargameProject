class_name ModelTokenView
extends Node2D

## Presenta una miniatura circular sin almacenar reglas de unidad.

var sprite: Sprite2D
var white_base: Polygon2D
var border: Line2D
var active_outline: Line2D

var model_id: String = ""
var owner_unit_id: String = ""
var coordinates: Vector2i
var token_radius: float = 20.0
var is_selected: bool = false


func _init() -> void:
	white_base = Polygon2D.new()
	white_base.name = "WhiteBase"
	white_base.color = Color.WHITE
	add_child(white_base)
	sprite = Sprite2D.new()
	sprite.name = "Sprite2D"
	add_child(sprite)
	border = Line2D.new()
	border.name = "Border"
	border.width = 2.5
	border.default_color = Color(0.16, 0.20, 0.24, 1.0)
	border.closed = true
	add_child(border)
	active_outline = Line2D.new()
	active_outline.name = "ActiveOutline"
	active_outline.width = 2.0
	active_outline.default_color = Color(0.3, 0.9, 1.0, 1.0)
	active_outline.closed = true
	add_child(active_outline)


func setup(model: ModelData, texture: Texture2D, new_radius: float, selected: bool, active: bool = false) -> void:
	if model == null or texture == null:
		push_error("No se puede crear una ficha sin datos de miniatura e imagen.")
		return
	model_id = model.model_id
	owner_unit_id = model.owner_unit_id
	coordinates = model.coordinates
	token_radius = new_radius
	is_selected = selected
	var base_points := _circle_points(token_radius - 1.0)
	white_base.polygon = _circle_points(token_radius - 4.0)
	border.points = base_points
	border.default_color = Color(1.0, 0.68, 0.18, 1.0) if selected else Color(0.16, 0.20, 0.24, 1.0)
	active_outline.points = _circle_points(token_radius + 2.0)
	active_outline.visible = active
	sprite.texture = texture
	var circular_material := ShaderMaterial.new()
	circular_material.shader = load("res://shaders/circular_image.gdshader")
	sprite.material = circular_material
	var texture_side := maxf(texture.get_size().x, texture.get_size().y)
	var image_diameter := maxf(token_radius * 1.25, 1.0)
	sprite.scale = Vector2.ONE * (image_diameter / maxf(texture_side, 1.0))
	queue_redraw()


func set_selected(selected: bool) -> void:
	is_selected = selected
	queue_redraw()


func _draw() -> void:
	pass


func _circle_points(radius: float) -> PackedVector2Array:
	var points := PackedVector2Array()
	for index in range(48):
		var angle := TAU * float(index) / 48.0
		points.append(Vector2(cos(angle), sin(angle)) * radius)
	return points
