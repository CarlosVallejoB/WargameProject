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


static func find_formation_path(grid: HexGrid, start: Vector2i, requested_anchor: Vector2i, relative_positions: Array[Vector2i], blocked_cells: Dictionary, max_steps: int) -> Array[Vector2i]:
	var result: Array[Vector2i] = [start]
	if grid == null or relative_positions.is_empty() or max_steps <= 0:
		return result
	if not _formation_fits(grid, start, relative_positions, blocked_cells):
		return []
	var queue: Array[Vector2i] = [start]
	var came_from: Dictionary = {start: start}
	var depth: Dictionary = {start: 0}
	var best_anchor := start
	var best_distance := HexGridLogic.distance(start, requested_anchor)
	var queue_index := 0
	while queue_index < queue.size():
		var current: Vector2i = queue[queue_index]
		queue_index += 1
		var current_depth: int = depth[current]
		if current_depth >= max_steps:
			continue
		for neighbor in HexGridLogic.neighbors(current):
			if came_from.has(neighbor) or not _formation_fits(grid, neighbor, relative_positions, blocked_cells):
				continue
			came_from[neighbor] = current
			depth[neighbor] = current_depth + 1
			queue.append(neighbor)
			var candidate_distance := HexGridLogic.distance(neighbor, requested_anchor)
			if candidate_distance < best_distance:
				best_distance = candidate_distance
				best_anchor = neighbor
			if neighbor == requested_anchor:
				return _reconstruct_path(came_from, start, requested_anchor)
		if best_anchor == start:
			return result
	return _reconstruct_path(came_from, start, best_anchor)


static func _formation_fits(grid: HexGrid, anchor: Vector2i, relative_positions: Array[Vector2i], blocked_cells: Dictionary) -> bool:
	var occupied: Dictionary = {}
	for offset in relative_positions:
		var coordinates := anchor + offset
		if not grid.contains(coordinates) or blocked_cells.has(coordinates) or occupied.has(coordinates):
			return false
		occupied[coordinates] = true
	return true
