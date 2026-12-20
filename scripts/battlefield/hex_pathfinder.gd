class_name HexPathfinder
extends RefCounted

## Busca rutas de coste uniforme sobre casillas transitables del tablero.


static func find_path(grid: HexGrid, start: Vector2i, destination: Vector2i, blocked_cells: Dictionary) -> Array[Vector2i]:
	var result: Array[Vector2i] = []
	if grid == null or not grid.contains(start) or not grid.contains(destination):
		return result
	if start == destination:
		result.append(start)
		return result
	if blocked_cells.has(destination):
		return result
	var queue: Array[Vector2i] = [start]
	var came_from: Dictionary = {start: start}
	var queue_index := 0
	while queue_index < queue.size():
		var current: Vector2i = queue[queue_index]
		queue_index += 1
		for neighbor in HexGridLogic.neighbors(current):
			if not grid.contains(neighbor) or blocked_cells.has(neighbor) or came_from.has(neighbor):
				continue
			came_from[neighbor] = current
			if neighbor == destination:
				return _reconstruct_path(came_from, start, destination)
			queue.append(neighbor)
	return result


static func _reconstruct_path(came_from: Dictionary, start: Vector2i, destination: Vector2i) -> Array[Vector2i]:
	var reversed: Array[Vector2i] = [destination]
	var current := destination
	while current != start:
		current = came_from[current]
		reversed.append(current)
	reversed.reverse()
	return reversed
