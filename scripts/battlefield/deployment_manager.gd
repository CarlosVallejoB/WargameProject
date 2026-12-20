class_name DeploymentManager
extends RefCounted

## Calcula un plan de despliegue completo sin modificar el tablero ni las unidades.

var last_error: String = ""


func plan_deployment(unit: UnitData, anchor: Vector2i, grid: HexGrid, occupied_cells: Dictionary) -> Array[Vector2i]:
	last_error = ""
	var result: Array[Vector2i] = []
	if unit == null:
		last_error = "No se encontró la unidad seleccionada."
		return result
	if unit.is_deployed:
		last_error = "Esta unidad ya está desplegada."
		return result
	if not grid.contains(anchor):
		last_error = "La casilla está fuera del tablero."
		return result
	if occupied_cells.has(anchor):
		last_error = "La casilla ya está ocupada."
		return result
	if unit.model_count == 1:
		result.append(anchor)
		return result
	if unit.model_count != 3:
		last_error = "Esta unidad no tiene una distribución de despliegue disponible."
		return result

	var free_neighbors: Array[Vector2i] = []
	for neighbor in HexGridLogic.neighbors(anchor):
		if grid.contains(neighbor) and not occupied_cells.has(neighbor):
			free_neighbors.append(neighbor)
	if free_neighbors.size() < 2:
		last_error = "No hay suficientes casillas vecinas libres para desplegar toda la unidad."
		return result

	var first_position := Vector2i.ZERO
	var second_position := Vector2i.ZERO
	var best_distance := 3
	for first_index in range(free_neighbors.size()):
		for second_index in range(first_index + 1, free_neighbors.size()):
			var first_candidate := free_neighbors[first_index]
			var second_candidate := free_neighbors[second_index]
			var candidate_distance := HexGridLogic.distance(first_candidate, second_candidate)
			if candidate_distance < best_distance:
				best_distance = candidate_distance
				first_position = first_candidate
				second_position = second_candidate
				if best_distance == 1:
					break
		if best_distance == 1:
			break
	if best_distance > 2:
		last_error = "No se pudo encontrar una formación completa en casillas vecinas."
		return result

	result.append(anchor)
	result.append(first_position)
	result.append(second_position)
	return result
