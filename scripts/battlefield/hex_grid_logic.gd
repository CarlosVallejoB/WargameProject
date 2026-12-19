class_name HexGridLogic
extends RefCounted

## Funciones puras para coordenadas axiales y geometría hexagonal pointy-top.

const SQRT_THREE := 1.7320508075688772
const AXIAL_DIRECTIONS: Array[Vector2i] = [
	Vector2i(1, 0),
	Vector2i(1, -1),
	Vector2i(0, -1),
	Vector2i(-1, 0),
	Vector2i(-1, 1),
	Vector2i(0, 1),
]


static func offset_to_axial(column: int, row: int) -> Vector2i:
	var row_shift := floori(float(row) / 2.0)
	return Vector2i(column - row_shift, row)


static func axial_to_offset(coordinates: Vector2i) -> Vector2i:
	var row_shift := floori(float(coordinates.y) / 2.0)
	return Vector2i(coordinates.x + row_shift, coordinates.y)


static func distance(first: Vector2i, second: Vector2i) -> int:
	var dq := first.x - second.x
	var dr := first.y - second.y
	return floori(float(absi(dq) + absi(dr) + absi(dq + dr)) / 2.0)


static func neighbors(coordinates: Vector2i) -> Array[Vector2i]:
	var result: Array[Vector2i] = []
	for direction in AXIAL_DIRECTIONS:
		result.append(coordinates + direction)
	return result


static func axial_to_pixel(coordinates: Vector2i, hex_radius: float) -> Vector2:
	return Vector2(
		SQRT_THREE * hex_radius * (coordinates.x + coordinates.y * 0.5),
		1.5 * hex_radius * coordinates.y
	)


static func pixel_to_axial(point: Vector2, hex_radius: float) -> Vector2i:
	if hex_radius <= 0.0:
		return Vector2i.ZERO
	var q := (SQRT_THREE / 3.0 * point.x - point.y / 3.0) / hex_radius
	var r := (2.0 / 3.0 * point.y) / hex_radius
	return _cube_round(q, r)


static func hex_corners(hex_radius: float) -> PackedVector2Array:
	var corners := PackedVector2Array()
	for index in range(6):
		var angle := deg_to_rad(-90.0 + 60.0 * index)
		corners.append(Vector2(cos(angle), sin(angle)) * hex_radius)
	return corners


static func _cube_round(q: float, r: float) -> Vector2i:
	var cube_x := q
	var cube_z := r
	var cube_y := -cube_x - cube_z
	var rounded_x := roundi(cube_x)
	var rounded_y := roundi(cube_y)
	var rounded_z := roundi(cube_z)
	var x_difference := absf(float(rounded_x) - cube_x)
	var y_difference := absf(float(rounded_y) - cube_y)
	var z_difference := absf(float(rounded_z) - cube_z)
	if x_difference > y_difference and x_difference > z_difference:
		rounded_x = -rounded_y - rounded_z
	elif y_difference > z_difference:
		rounded_y = -rounded_x - rounded_z
	else:
		rounded_z = -rounded_x - rounded_y
	return Vector2i(rounded_x, rounded_z)
